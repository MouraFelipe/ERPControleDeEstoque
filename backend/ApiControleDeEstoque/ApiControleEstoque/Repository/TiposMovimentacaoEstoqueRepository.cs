using ApiControleEstoque.Models;
using ApiControleEstoque.Models.ViewModels;
using Dapper;
using Microsoft.Data.SqlClient;

namespace ApiControleEstoque.Repository
{
    public class TiposMovimentacaoEstoqueRepository
    {
        private static readonly string _connectionString;

        static TiposMovimentacaoEstoqueRepository()
        {
            var config = new ConfigurationBuilder()
                .SetBasePath(Directory.GetCurrentDirectory())
                .AddJsonFile("appsettings.json")
                .Build();
            _connectionString = config.GetConnectionString("DefaultConnection")!;
        }

        public static async Task<List<TiposMovimentacaoEstoque>> GetAllTiposMovimentacaoEstoquesAsync()
        {
            var query = "SELECT IdTipoMovimentacaoEstoque, Descricao FROM TiposMovimentacaoEstoque";
            using var connection = new SqlConnection(_connectionString);
            var listTiposMovimentacaoEstoque = await connection.QueryAsync<TiposMovimentacaoEstoque>(query);
            return listTiposMovimentacaoEstoque.AsList();
        }


        public static async Task<TiposMovimentacaoEstoque?> GetTiposMovimentacaoEstoqueByIdAsync(long idTipoMovimentacaoEstoque)
        {
            if (idTipoMovimentacaoEstoque <= 0) return null;

            var query = "SELECT IdTipoMovimentacaoEstoque, Descricao FROM TiposMovimentacaoEstoque WHERE IdTipoMovimentacaoEstoque = @Id";
            using var connection = new SqlConnection(_connectionString);
            var tipoMovimentacaoEstoque = await connection.QueryFirstOrDefaultAsync<TiposMovimentacaoEstoque>(query, new {Id = idTipoMovimentacaoEstoque});
            return tipoMovimentacaoEstoque;
        }



        public static async Task<List<MovimentacoesEstoqueViewModel>> GetMovimentacoesPorTipoAsync(long idTipoMovimentacaoEstoque)
        {
            if (idTipoMovimentacaoEstoque <= 0) return new List<MovimentacoesEstoqueViewModel>();
            var query = @"
                SELECT 
                    m.IdMovimentacaoEstoque,
                    m.Quantidade,
                    m.DataHora AS DataMovimentacao,
                    t.Descricao AS TipoMovimentacao,
                    p.Descricao AS ProdutoNome,
                    e.Descricao AS EstoqueNome,
                    te.Descricao AS TipoEstoqueNome,
                    fs.Nome AS FuncionarioSolicitador,
                    fa.Nome AS FuncionarioAutenticador,
                    m.Descricao AS Observacao
                FROM MovimentacoesEstoque m
                INNER JOIN TiposMovimentacaoEstoque t ON m.IdTipoMovimentacaoEstoque = t.IdTipoMovimentacaoEstoque
                INNER JOIN Produtos p ON m.IdProduto = p.IdProduto
                INNER JOIN Estoque e ON m.IdEstoque = e.IdEstoque
                INNER JOIN TiposEstoque te ON e.IdTipoEstoque = te.IdTipoEstoque
                INNER JOIN Funcionarios fs ON m.IdFuncionarioSolicitador = fs.IdFuncionario
                LEFT JOIN Funcionarios fa ON m.IdFuncionarioAutenticador = fa.IdFuncionario
                WHERE m.IdTipoMovimentacaoEstoque = @idTipoMovimentacaoEstoque";          
                using var connection = new SqlConnection(_connectionString);
            var list = await connection.QueryAsync<MovimentacoesEstoqueViewModel>(query, new { idTipoMovimentacaoEstoque });
            return list?.AsList() ?? new List<MovimentacoesEstoqueViewModel>();
        }

        public static async Task<List<TiposMovimentacaoEstoque>> ConsultarPorDescricaoAsync(string queryConsultar)
        {
            if (string.IsNullOrWhiteSpace(queryConsultar)) return new List<TiposMovimentacaoEstoque>();
            var query = "SELECT * FROM TiposMovimentacaoEstoque WHERE Descricao LIKE @query OR idTipoMovimentacaoEstoque LIKE @query";
            using var connection = new SqlConnection(_connectionString);
            var list = await connection.QueryAsync<TiposMovimentacaoEstoque>(query, new { query = $"%{queryConsultar}%" });
            return list.AsList();
        }

        public static async Task<int> GetQuantidadeMovimentacaoByTipoMovimentacaoEstoqueAsnyc(long idTipoMovimentacaoEstoque)
        {
            if (idTipoMovimentacaoEstoque <= 0) return -1;
            var query = @"
            SELECT COUNT(idMovimentacaoEstoque)
            FROM MovimentacoesEstoque m
            WHERE m.idTipoMovimentacaoEstoque = @Id
";
            using var connection = new SqlConnection(_connectionString);
            return await connection.ExecuteScalarAsync<int>(query, new { Id = idTipoMovimentacaoEstoque });
        }

        public static async Task<bool> ExistsDescricaoAsync(string descricao, long? idAtual = null)
        {
            var query = "SELECT COUNT(1) FROM TiposMovimentacaoEstoque WHERE Descricao = @descricao";

            if (idAtual != null)
                query += " AND IdTipoMovimentacaoEstoque != @idAtual";

            using var connection = new SqlConnection(_connectionString);
            var count = await connection.ExecuteScalarAsync<int>(query, new { Descricao = descricao, idAtual });
            return count > 0;
        }

        public static async Task<int> CreateTiposMovimentacaoEstoquesAsync(TiposMovimentacaoEstoque tipo)
        {
            if (string.IsNullOrWhiteSpace(tipo.Descricao)) return -1;
            var existsDescricao = await ExistsDescricaoAsync(tipo.Descricao);
            if (existsDescricao) return 0;

            var query = "INSERT INTO TiposMovimentacaoEstoque (Descricao) VALUES (@Descricao)";
            using var connection = new SqlConnection(_connectionString);
            return await connection.ExecuteAsync(query, new { tipo.Descricao });
        }

        public static async Task<int> UpdateTiposMovimentacaoEstoquesAsync(TiposMovimentacaoEstoque tipo)
        {
            if (string.IsNullOrWhiteSpace(tipo.Descricao)) return -1;
            var existsDescricao = await ExistsDescricaoAsync(tipo.Descricao, tipo.IdTipoMovimentacaoEstoque);
            if (existsDescricao) return 0;

            var query = "UPDATE TiposMovimentacaoEstoque SET Descricao = @Descricao WHERE IdTipoMovimentacaoEstoque = @IdTipoMovimentacaoEstoque";
            using var connection = new SqlConnection(_connectionString);
            var affectedRows = await connection.ExecuteAsync(query, new { tipo.Descricao, tipo.IdTipoMovimentacaoEstoque });
            return affectedRows;
        }

        public static async Task<int> DeleteTiposMovimentacaoEstoquesAsync(long IdTipoMovimentacaoEstoque)
        {
            if (IdTipoMovimentacaoEstoque <= 0) return 0;
            var query = "DELETE FROM TiposMovimentacaoEstoque WHERE IdTipoMovimentacaoEstoque = @IdTipoMovimentacaoEstoque";
            using var connection = new SqlConnection(_connectionString);
            return await connection.ExecuteAsync(query, new { IdTipoMovimentacaoEstoque });
        }
    }
}
