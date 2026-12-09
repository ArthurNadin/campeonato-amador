using System.Data;
using System.Text.Json;
using Microsoft.Data.SqlClient;
using QuestPDF.Fluent;
using QuestPDF.Helpers;
using QuestPDF.Infrastructure;

internal static class Program
{
    private static readonly string[] Tables = [
        "Pessoa", "Atleta", "Arbitro", "Campeonato", "Modalidade", "Categoria", "Edicao",
        "Time", "InscricaoTime", "Vinculo", "Rodada", "Partida", "Escalacao", "Gol", "Cartao", "Suspensao"
    ];

    private sealed record Report(string Title, string Sql);
    private sealed record ColumnInfo(string Name, bool IsPrimaryKey, bool IsIdentity, bool IsComputed, bool IsNullable, bool HasDefault);

    private static readonly Report[] Reports = [
        new("Classificação da edição", """
            WITH J AS (
              SELECT mandante_id time_id,gols_mandante gp,gols_visitante gc FROM dbo.Partida WHERE edicao_id=@edicaoId AND gols_mandante IS NOT NULL
              UNION ALL SELECT visitante_id,gols_visitante,gols_mandante FROM dbo.Partida WHERE edicao_id=@edicaoId AND gols_visitante IS NOT NULL
            ), S AS (
              SELECT time_id,COUNT(*) J,SUM(CASE WHEN gp>gc THEN 1 ELSE 0 END) V,SUM(CASE WHEN gp=gc THEN 1 ELSE 0 END) E,
                SUM(CASE WHEN gp<gc THEN 1 ELSE 0 END) D,SUM(gp) GP,SUM(gc) GC,SUM(CASE WHEN gp>gc THEN 3 WHEN gp=gc THEN 1 ELSE 0 END) P
              FROM J GROUP BY time_id
            )
            SELECT t.nome,COALESCE(s.P,0) P,COALESCE(s.J,0) J,COALESCE(s.V,0) V,COALESCE(s.E,0) E,COALESCE(s.D,0) D,
              COALESCE(s.GP,0) GP,COALESCE(s.GC,0) GC,COALESCE(s.GP,0)-COALESCE(s.GC,0) SG
            FROM dbo.InscricaoTime i JOIN dbo.[Time] t ON t.time_id=i.time_id LEFT JOIN S s ON s.time_id=t.time_id
            WHERE i.edicao_id=@edicaoId ORDER BY P DESC,V DESC,SG DESC,GP DESC,t.nome
            """),
        new("Artilheiros", """
            SELECT pe.pessoa_id,pe.nome,pe.sobrenome,COUNT(*) gols FROM dbo.Gol g JOIN dbo.Partida p ON p.edicao_id=g.edicao_id AND p.partida_id=g.partida_id
            JOIN dbo.Pessoa pe ON pe.pessoa_id=g.atleta_id WHERE p.edicao_id=@edicaoId AND g.gol_contra=0 AND g.atleta_id IS NOT NULL
            GROUP BY pe.pessoa_id,pe.nome,pe.sobrenome ORDER BY gols DESC,pe.nome,pe.sobrenome
            """),
        new("Suspensões ativas", """
            SELECT pe.nome,pe.sobrenome,s.motivo,s.partidas_pendentes FROM dbo.Suspensao s
            JOIN dbo.Pessoa pe ON pe.pessoa_id=s.atleta_id WHERE s.edicao_id=@edicaoId AND s.partidas_pendentes>0 ORDER BY pe.nome
            """),
        new("Aproveitamento dos mandantes", """
            SELECT t.nome,COUNT(*) partidas_mandante,SUM(CASE WHEN p.gols_mandante>p.gols_visitante THEN 1 ELSE 0 END) vitorias,
              CAST(100.0*SUM(CASE WHEN p.gols_mandante>p.gols_visitante THEN 1 ELSE 0 END)/NULLIF(COUNT(*),0) AS DECIMAL(5,2)) aproveitamento_pct
            FROM dbo.Partida p JOIN dbo.[Time] t ON t.time_id=p.mandante_id WHERE p.edicao_id=@edicaoId AND p.gols_mandante IS NOT NULL
            GROUP BY t.time_id,t.nome ORDER BY aproveitamento_pct DESC,t.nome
            """),
        new("Resultados da rodada", """
            SELECT r.numero,p.data_hora,tm.nome mandante,p.gols_mandante,tv.nome visitante,p.gols_visitante
            FROM dbo.Partida p JOIN dbo.Rodada r ON r.rodada_id=p.rodada_id JOIN dbo.[Time] tm ON tm.time_id=p.mandante_id
            JOIN dbo.[Time] tv ON tv.time_id=p.visitante_id WHERE p.edicao_id=@edicaoId AND r.numero=@rodadaNumero ORDER BY p.data_hora
            """),
        new("Elencos vigentes na data", """
            SELECT t.nome time,pe.nome,pe.sobrenome,v.data_inicio,v.data_fim FROM dbo.Vinculo v JOIN dbo.[Time] t ON t.time_id=v.time_id
            JOIN dbo.Pessoa pe ON pe.pessoa_id=v.atleta_id WHERE v.data_inicio<=@dataConsulta AND (v.data_fim IS NULL OR v.data_fim>=@dataConsulta)
            ORDER BY t.nome,pe.nome
            """),
        new("Partidas agendadas nos próximos sete dias", """
            SELECT p.data_hora,tm.nome mandante,tv.nome visitante,p.local FROM dbo.Partida p JOIN dbo.[Time] tm ON tm.time_id=p.mandante_id
            JOIN dbo.[Time] tv ON tv.time_id=p.visitante_id WHERE p.gols_mandante IS NULL AND p.data_hora>=GETDATE()
            AND p.data_hora<DATEADD(day,7,GETDATE()) ORDER BY p.data_hora
            """),
        new("Times inscritos sem partidas", """
            SELECT t.nome FROM dbo.InscricaoTime i JOIN dbo.[Time] t ON t.time_id=i.time_id WHERE i.edicao_id=@edicaoId
            AND NOT EXISTS(SELECT 1 FROM dbo.Partida p WHERE p.edicao_id=i.edicao_id AND (p.mandante_id=i.time_id OR p.visitante_id=i.time_id)) ORDER BY t.nome
            """),
        new("Partidas por árbitro", """
            SELECT a.arbitro_id,pe.nome,pe.sobrenome,COUNT(p.partida_id) partidas FROM dbo.Arbitro a JOIN dbo.Pessoa pe ON pe.pessoa_id=a.arbitro_id
            LEFT JOIN dbo.Partida p ON p.arbitro_id=a.arbitro_id GROUP BY a.arbitro_id,pe.nome,pe.sobrenome ORDER BY partidas DESC,a.arbitro_id
            """),
        new("Cartões amarelos por atleta", """
            SELECT pe.nome,pe.sobrenome,COUNT(*) amarelos FROM dbo.Cartao c JOIN dbo.Partida p ON p.partida_id=c.partida_id
            JOIN dbo.Pessoa pe ON pe.pessoa_id=c.atleta_id WHERE p.edicao_id=@edicaoId AND c.tipo='A'
            GROUP BY pe.pessoa_id,pe.nome,pe.sobrenome ORDER BY amarelos DESC,pe.pessoa_id
            """)
    ];

    private static string ConnectionString
    {
        get
        {
            if (!File.Exists("appsettings.json")) throw new FileNotFoundException("Copie appsettings.example.json para appsettings.json e configure a conexão.");
            using var json = JsonDocument.Parse(File.ReadAllText("appsettings.json"));
            return json.RootElement.GetProperty("ConnectionStrings").GetProperty("CampeonatoAmador").GetString()!;
        }
    }

    private static async Task Main()
    {
        QuestPDF.Settings.License = LicenseType.Community;
        try
        {
            await using var connection = new SqlConnection(ConnectionString);
            await connection.OpenAsync();
            Console.WriteLine("Conectado ao banco CampeonatoAmador.");
            while (true)
            {
                Console.WriteLine("\n=== Campeonato amador ===\n1. CRUD de entidades\n2. Executar consultas\n3. Gerar relatório PDF (consultas e tabelas)\n0. Sair");
                try { switch (ReadInt("Opção: "))
                {
                    case 1: await CrudMenu(connection); break;
                    case 2: await QueryMenu(connection); break;
                    case 3: await ExportPdf(connection); break;
                    case 0: return;
                    default: Console.WriteLine("Opção inválida."); break;
                }} catch(Exception ex) { Console.WriteLine($"Não foi possível concluir a operação: {ex.Message}"); }
            }
        }
        catch (Exception ex) { Console.WriteLine($"Falha: {ex.Message}"); }
    }

    private static async Task CrudMenu(SqlConnection c)
    {
        var table = Pick(Tables, "Entidade"); if (table is null) return;
        Console.WriteLine($"\n{table}: 1 listar, 2 incluir, 3 editar, 4 excluir, 0 voltar");
        try { switch (ReadInt("Operação: "))
        {
            case 1: await ListRows(c, table); break;
            case 2: await InsertRow(c, table); break;
            case 3: await UpdateRow(c, table); break;
            case 4: await DeleteRow(c, table); break;
        }} catch(SqlException ex){Console.WriteLine($"O banco recusou a operação: {ex.Message}");}
    }

    private static async Task<List<ColumnInfo>> GetColumns(SqlConnection c, string table)
    {
        const string sql = """
            SELECT c.name,CAST(CASE WHEN pk.column_id IS NULL THEN 0 ELSE 1 END AS bit) is_pk,c.is_identity,c.is_computed,c.is_nullable,
              CAST(CASE WHEN c.default_object_id<>0 THEN 1 ELSE 0 END AS bit) has_default
            FROM sys.tables t JOIN sys.schemas s ON s.schema_id=t.schema_id JOIN sys.columns c ON c.object_id=t.object_id
            LEFT JOIN (SELECT ic.object_id,ic.column_id FROM sys.indexes i JOIN sys.index_columns ic ON ic.object_id=i.object_id AND ic.index_id=i.index_id WHERE i.is_primary_key=1) pk
              ON pk.object_id=c.object_id AND pk.column_id=c.column_id
            WHERE s.name='dbo' AND t.name=@table ORDER BY c.column_id
            """;
        await using var cmd = new SqlCommand(sql,c); cmd.Parameters.AddWithValue("@table",table);
        var result = new List<ColumnInfo>(); await using var r = await cmd.ExecuteReaderAsync();
        while (await r.ReadAsync()) result.Add(new(r.GetString(0),r.GetBoolean(1),r.GetBoolean(2),r.GetBoolean(3),r.GetBoolean(4),r.GetBoolean(5)));
        return result;
    }

    private static async Task ListRows(SqlConnection c, string table)
    {
        var cols=await GetColumns(c,table); var key=cols.FirstOrDefault(x=>x.IsPrimaryKey)?.Name ?? throw new InvalidOperationException("Tabela sem chave primária.");
        var data=await Load(c,$"SELECT TOP (100) * FROM dbo.[{table}] ORDER BY [{key}]",null); Print(data);
    }

    private static async Task InsertRow(SqlConnection c, string table)
    {
        var cols=(await GetColumns(c,table)).Where(x=>!x.IsIdentity&&!x.IsComputed).ToList();
        var values=new List<(ColumnInfo Col,string Value)>();
        foreach(var col in cols)
        {
            Console.Write($"{col.Name}{(col.IsNullable?" (opcional)":"")}{(col.HasDefault?" (Enter usa padrão)":"")}: ");
            var value=Console.ReadLine() ?? "";
            if(col.HasDefault && value.Length==0) continue;
            values.Add((col,value));
        }
        var sql=$"INSERT dbo.[{table}] ({string.Join(",",values.Select(v=>$"[{v.Col.Name}]"))}) VALUES ({string.Join(",",values.Select((_,i)=>$"@p{i}"))})";
        await using var cmd=new SqlCommand(sql,c);
        for(var i=0;i<values.Count;i++) AddValue(cmd,$"@p{i}",values[i].Value,values[i].Col.IsNullable);
        await cmd.ExecuteNonQueryAsync(); Console.WriteLine("Registro incluído.");
    }

    private static async Task UpdateRow(SqlConnection c,string table)
    {
        var cols=await GetColumns(c,table); var key=cols.First(x=>x.IsPrimaryKey); var id=ReadInt($"{key.Name}: ");
        var editable=cols.Where(x=>!x.IsPrimaryKey&&!x.IsIdentity&&!x.IsComputed).ToList();
        var changes=new List<(ColumnInfo Col,string Value)>();
        foreach(var col in editable){Console.Write($"{col.Name} (Enter mantém, ~ limpa se opcional): ");var v=Console.ReadLine()??"";if(v.Length>0)changes.Add((col,v));}
        if(changes.Count==0){Console.WriteLine("Nada alterado.");return;}
        var sql=$"UPDATE dbo.[{table}] SET {string.Join(",",changes.Select((x,i)=>$"[{x.Col.Name}]=@p{i}"))} WHERE [{key.Name}]=@id";
        await using var cmd=new SqlCommand(sql,c);cmd.Parameters.AddWithValue("@id",id);
        for(var i=0;i<changes.Count;i++)AddValue(cmd,$"@p{i}",changes[i].Value,changes[i].Col.IsNullable);
        if(await cmd.ExecuteNonQueryAsync()==0)Console.WriteLine("Registro não encontrado.");else Console.WriteLine("Registro atualizado.");
    }

    private static async Task DeleteRow(SqlConnection c,string table)
    {
        var key=(await GetColumns(c,table)).First(x=>x.IsPrimaryKey);var id=ReadInt($"{key.Name}: ");
        await using var cmd=new SqlCommand($"DELETE dbo.[{table}] WHERE [{key.Name}]=@id",c);cmd.Parameters.AddWithValue("@id",id);
        if(await cmd.ExecuteNonQueryAsync()==0)Console.WriteLine("Registro não encontrado.");else Console.WriteLine("Registro excluído.");
    }

    private static void AddValue(SqlCommand cmd,string name,string value,bool nullable)
    {
        if(value=="~" && nullable){cmd.Parameters.AddWithValue(name,DBNull.Value);return;}
        cmd.Parameters.AddWithValue(name,value);
    }

    private static async Task QueryMenu(SqlConnection c)
    {
        for(var i=0;i<Reports.Length;i++)Console.WriteLine($"{i+1}. {Reports[i].Title}");
        var n=ReadInt("Consulta (0 volta): "); if(n<1||n>Reports.Length)return;
        var report=Reports[n-1];var edition=report.Sql.Contains("@edicaoId")?ReadInt("ID da edição: "):1;
        var round=report.Sql.Contains("@rodadaNumero")?ReadInt("Número da rodada: "):1;
        var data=await RunReport(c,report,edition,round);Console.WriteLine(report.Title);Print(data);
    }

    private static async Task<DataTable> RunReport(SqlConnection c,Report report,int editionId=1,int roundNumber=1)
    {
        await using var cmd=new SqlCommand(report.Sql,c);
        if(report.Sql.Contains("@edicaoId"))cmd.Parameters.AddWithValue("@edicaoId",editionId);
        if(report.Sql.Contains("@rodadaNumero"))cmd.Parameters.AddWithValue("@rodadaNumero",roundNumber);
        if(report.Sql.Contains("@dataConsulta"))cmd.Parameters.AddWithValue("@dataConsulta",new DateTime(2026,12,1));
        await using var reader=await cmd.ExecuteReaderAsync();var table=new DataTable();table.Load(reader);return table;
    }

    private static async Task<DataTable> Load(SqlConnection c,string sql,Action<SqlCommand>? configure)
    {
        await using var cmd=new SqlCommand(sql,c);configure?.Invoke(cmd);await using var r=await cmd.ExecuteReaderAsync();var t=new DataTable();t.Load(r);return t;
    }

    private static async Task ExportPdf(SqlConnection c)
    {
        var sections=new List<(string,DataTable)>();
        foreach(var report in Reports)sections.Add((report.Title,await RunReport(c,report)));
        foreach(var table in Tables)sections.Add(($"Tabela {table}",await Load(c,$"SELECT TOP (500) * FROM dbo.[{table}]",null)));
        var path=Path.GetFullPath(Path.Combine("Relatorios","CampeonatoAmador.pdf"));Directory.CreateDirectory(Path.GetDirectoryName(path)!);
        Document.Create(doc=>doc.Page(page=>{
            page.Size(PageSizes.A4.Landscape());page.Margin(25);page.DefaultTextStyle(x=>x.FontSize(8));
            page.Header().Text("Campeonato amador - Consultas e tabelas").FontSize(16).Bold().FontColor(Colors.Blue.Darken2);
            page.Content().Column(col=>{
                col.Spacing(12);
                foreach(var (title,data) in sections){
                    col.Item().Text(title).FontSize(12).Bold();
                    if(data.Columns.Count==0){col.Item().Text("Sem colunas.");continue;}
                    col.Item().Table(tab=>{
                        tab.ColumnsDefinition(cd=>{foreach(DataColumn _ in data.Columns)cd.RelativeColumn();});
                        tab.Header(h=>{foreach(DataColumn column in data.Columns)h.Cell().Background(Colors.Grey.Lighten2).Padding(3).Text(column.ColumnName).Bold();});
                        foreach(DataRow row in data.Rows)foreach(var value in row.ItemArray)tab.Cell().BorderBottom(0.4f).BorderColor(Colors.Grey.Lighten2).Padding(3).Text(value==DBNull.Value?"":Convert.ToString(value)??"");
                    });
                }
            });
            page.Footer().AlignRight().Text(x=>{x.Span("Gerado em ");x.Span(DateTime.Now.ToString("dd/MM/yyyy HH:mm"));});
        })).GeneratePdf(path);
        Console.WriteLine($"PDF salvo em {path}");
    }

    private static string? Pick(string[] options,string title)
    {
        Console.WriteLine($"\n{title}:");for(var i=0;i<options.Length;i++)Console.WriteLine($"{i+1}. {options[i]}");
        var n=ReadInt("Número (0 volta): ");return n>=1&&n<=options.Length?options[n-1]:null;
    }

    private static int ReadInt(string prompt){Console.Write(prompt);return int.TryParse(Console.ReadLine(),out var n)?n:-1;}
    private static void Print(DataTable t)
    {
        if(t.Rows.Count==0){Console.WriteLine("Nenhum registro.");return;}
        Console.WriteLine(string.Join(" | ",t.Columns.Cast<DataColumn>().Select(c=>c.ColumnName)));
        foreach(DataRow row in t.Rows)Console.WriteLine(string.Join(" | ",row.ItemArray.Select(v=>v==DBNull.Value?"NULL":Convert.ToString(v))));
    }
}
