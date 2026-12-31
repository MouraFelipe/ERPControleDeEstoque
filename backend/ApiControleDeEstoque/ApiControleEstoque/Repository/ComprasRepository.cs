using ApiControleEstoque.Models;
using ApiControleEstoque.Models.ViewModels;
using Dapper;
using Microsoft.Data.SqlClient;

namespace ApiControleEstoque.Repository
{
    public class ComprasRepository
    {
        private static readonly string _connectionString;

        static ComprasRepository()
        {
            var config = new ConfigurationBuilder()
                .SetBasePath(Directory.GetCurrentDirectory())
                .AddJsonFile("appsettings.json")
                .Build();
            _connectionString = config.GetConnectionString("DefaultConnection") ?? "";
        }

        // Lista todas as compras com os nomes dos produtos e fornecedores (JOINs).
        public static async Task<List<ComprasViewModel>> GetAllComprasAsync()
        {
            var query = @"
                SELECT c.IdCompra, c.IdFornecedor, c.IdProduto, c.Data, c.Quantidade, f.CNPJ,
                       f.Nome AS FornecedorNome, p.Descricao AS ProdutoDescricao, p.CodBarras AS CodBarras
                FROM Compras c
                LEFT JOIN Fornecedores f ON c.IdFornecedor = f.IdFornecedor
                LEFT JOIN Produtos p ON c.IdProduto = p.IdProduto";
            using var connection = new SqlConnection(_connectionString);
            var list = await connection.QueryAsync<ComprasViewModel>(query);
            return list.AsList();
        }

        // Busca uma compra específica por ID com dados detalhados.
        public static async Task<ComprasViewModel?> GetByIdComprasAsync(long idCompra)
        {
            if (idCompra <= 0) return null;
            var query = @"
                SELECT c.IdCompra, c.IdFornecedor, c.IdProduto, c.Data, c.Quantidade,f.CNPJ,
                       f.Nome AS FornecedorNome, p.Descricao AS ProdutoDescricao, p.CodBarras AS CodBarras
                FROM Compras c
                LEFT JOIN Fornecedores f ON c.IdFornecedor = f.IdFornecedor
                LEFT JOIN Produtos p ON c.IdProduto = p.IdProduto
                WHERE c.IdCompra = @idCompra";
            using var connection = new SqlConnection(_connectionString);
            return await connection.QueryFirstOrDefaultAsync<ComprasViewModel>(query, new { idCompra });
        }

        // Filtra compras de um fornecedor específico.
        public static async Task<List<ComprasViewModel>> GetComprasByFornecedorAsync(long idFornecedor)
        {
            if (idFornecedor <= 0) return new List<ComprasViewModel>();
            var query = @"
                SELECT c.IdCompra, c.IdFornecedor, c.IdProduto, c.Data, c.Quantidade, f.CNPJ,
                       f.Nome AS FornecedorNome, p.Descricao AS ProdutoDescricao, p.CodBarras AS CodBarras
                FROM Compras c
                LEFT JOIN Fornecedores f ON c.IdFornecedor = f.IdFornecedor
                LEFT JOIN Produtos p ON c.IdProduto = p.IdProduto
                WHERE c.IdFornecedor = @idFornecedor";
            using var connection = new SqlConnection(_connectionString);
            var list = await connection.QueryAsync<ComprasViewModel>(query, new { idFornecedor });
            return list.AsList();
        }

        // Filtra compras de um produto específico.
        public static async Task<List<Compras>> GetComprasByProdutoIdAsync(long idProduto)
        {
            if (idProduto <= 0) return new List<Compras>();
            var query = "SELECT * FROM Compras WHERE IdProduto = @idProduto";
            using var connection = new SqlConnection(_connectionString);
            var list = await connection.QueryAsync<Compras>(query, new { idProduto });
            return list.AsList();
        }

        // Filtra compras por período de data.
        public static async Task<List<Compras>> GetComprasByPeriodoAsync(DateTime inicio, DateTime fim)
        {
            var query = "SELECT * FROM Compras WHERE Data BETWEEN @inicio AND @fim";
            using var connection = new SqlConnection(_connectionString);
            var list = await connection.QueryAsync<Compras>(query, new { inicio, fim });
            return list.AsList();
        }

        // Retorna uma ficha técnica completa da compra (incluindo CNPJ e detalhes).
        public static async Task<ComprasViewModel?> GetCompraCompletaAsync(long idCompra)
        {
            if (idCompra <= 0) return null;
            var query = @"
                SELECT c.IdCompra, c.Data, c.Quantidade,
                       f.IdFornecedor, f.Nome AS FornecedorNome, f.CNPJ,
                       p.IdProduto, p.Descricao AS ProdutoDescricao, p.CodBarras AS CodBarras
                FROM Compras c
                INNER JOIN Fornecedores f ON c.IdFornecedor = f.IdFornecedor
                INNER JOIN Produtos p ON c.IdProduto = p.IdProduto
                WHERE c.IdCompra = @idCompra";

            using var connection = new SqlConnection(_connectionString);
            return await connection.QueryFirstOrDefaultAsync<ComprasViewModel>(query, new { idCompra });
        }

        // Pesquisa compras usando filtros cruzados enviados via JSON (POST).
        public static async Task<List<ComprasViewModel>> ConsultarPorTudoAsync(FiltroParaCompra filtro)
        {
            var query = @"
        SELECT c.*, f.Nome AS FornecedorNome, p.Descricao AS ProdutoDescricao, p.CodBarras
        FROM Compras c
        INNER JOIN Fornecedores f ON c.IdFornecedor = f.IdFornecedor
        INNER JOIN Produtos p ON c.IdProduto = p.IdProduto
        WHERE (@DataInicio IS NULL OR c.Data >= @DataInicio)
          AND (@DataFim IS NULL OR c.Data <= @DataFim)
          AND (
              @BuscaTextual IS NULL 
              OR f.Nome LIKE '%' + @BuscaTextual + '%' 
              OR p.Descricao LIKE '%' + @BuscaTextual + '%'
              OR p.CodBarras LIKE '%' + @BuscaTextual + '%' -- Busca por Código de Barras
              OR CAST(c.IdCompra AS VARCHAR) = @BuscaTextual
          )";
            using var connection = new SqlConnection(_connectionString);
            var list = await connection.QueryAsync<ComprasViewModel>(query, new
            {
                filtro.DataInicio,
                filtro.DataFim,
                // Certifique-se que sua classe FiltroParaCompra tem a propriedade 'BuscaTextual'
                filtro.BuscaTextual
            });
            return list.AsList();
        }

        private static async Task<int> ValidarEntidadesCompraAsync(
            long idProduto,
            long idFornecedor,
            long idSolicitador,
            long idAutenticador,
            long idEstoque)
        {
            if (await ProdutosRepository.GetByIdAsync(idProduto) == null) return -3;
            if (await FornecedoresRepository.GetByIdFornecedorAsync(idFornecedor) == null) return -5;
            if (await FuncionariosRepository.GetByIdFuncionarioAsync(idSolicitador) == null) return -6;
            
            var autenticador = await FuncionariosRepository.GetByIdFuncionarioAsync(idAutenticador);
            if (autenticador == null) return -7;
            if (!FuncionariosRepository.EhGestor(autenticador)) return -4;

            if (await EstoqueRepository.GetByIdAsync(idEstoque) == null) return -8;

            return 1;
        }

        // OPERAÇÃO MESTRE: Registra a Compra e automaticamente dá entrada no estoque físico.
        public static async Task<int> ComprarAsync(SolicitacaoCompra solicitacao)
        {
            if (solicitacao.Quantidade <= 0) return -1;
            if (solicitacao.IdProduto <= 0 ||
                solicitacao.IdFornecedor <= 0 ||
                solicitacao.IdFuncionarioSolicitador <= 0 ||
                solicitacao.IdFuncionarioAutenticador <= 0)
                return -2;

            // Mantemos o IdEstoque hardcoded como 2 conforme solicitado
            const long idEstoqueHardcoded = 2;

            var validacao = await ValidarEntidadesCompraAsync(
                solicitacao.IdProduto,
                solicitacao.IdFornecedor,
                solicitacao.IdFuncionarioSolicitador,
                solicitacao.IdFuncionarioAutenticador,
                idEstoqueHardcoded);

            if (validacao != 1) return validacao;

            using var connection = new SqlConnection(_connectionString);
            await connection.OpenAsync();
            using var transaction = connection.BeginTransaction();

            try
            {
                // 1. Cadastra a Compra
                var queryCompra = @"
                    INSERT INTO Compras (IdFornecedor, IdProduto, Data, Quantidade)
                    VALUES (@IdFornecedor, @IdProduto, @Data, @Quantidade);
                    SELECT CAST(SCOPE_IDENTITY() as int);";

                var idCompra = await connection.QuerySingleAsync<int>(queryCompra, solicitacao, transaction);

                // 2. Automático: Registrar Movimentação de Estoque de Entrada (Tipo 1)
                await MovimentacoesEstoqueRepository.GravarAsync(connection, transaction, new MovimentacoesEstoque
                {
                    IdCompra = idCompra,
                    IdEstoque = idEstoqueHardcoded,
                    IdTipoMovimentacaoEstoque = 1,
                    IdFuncionarioSolicitador = solicitacao.IdFuncionarioSolicitador,
                    IdFuncionarioAutenticador = solicitacao.IdFuncionarioAutenticador,
                    IdProduto = solicitacao.IdProduto,
                    Quantidade = solicitacao.Quantidade,
                    DataHora = solicitacao.Data,
                    Observacao = "Entrada automática por compra registrada"
                });

                transaction.Commit();
                return idCompra;
            }
            catch
            {
                transaction.Rollback();
                throw;
            }
        }

        // Cadastra uma compra simples (apenas registro, sem afetar estoque físico).
        public static async Task<int> CreateCompraAsync(Compras compra)
        {
            if (compra.Quantidade <= 0) return -1;

            var query = @"
                INSERT INTO Compras (IdFornecedor, IdProduto, Data, Quantidade)
                VALUES (@IdFornecedor, @IdProduto, @Data, @Quantidade)";

            using var connection = new SqlConnection(_connectionString);
            try
            {
                return await connection.ExecuteAsync(query, compra);
            }
            catch (SqlException ex)
            {
                if (ex.Number == 547) return -2;
                throw;
            }
        }

        // Atualiza uma compra e acerta o estoque com a diferença.
        public static async Task<int> UpdateComprasAsync(Compras compra)
        {
            if (compra.IdCompra <= 0 || compra.Quantidade <= 0) return -1;

            var query = @"
                UPDATE Compras
                SET IdFornecedor = @IdFornecedor,
                    IdProduto = @IdProduto,
                    Data = @Data,
                    Quantidade = @Quantidade
                WHERE IdCompra = @IdCompra";

            return await MudarCompraAsync(query, compra, $"Compra {compra.IdCompra} alterada");
        }

        // Exclui uma compra e tira do estoque o que entrou por ela.
        public static async Task<int> DeleteComprasAsync(long idCompra)
        {
            if (idCompra <= 0) return 0;
            var query = "DELETE FROM Compras WHERE IdCompra = @IdCompra";
            return await MudarCompraAsync(query, new Compras { IdCompra = idCompra }, $"Compra {idCompra} excluída");
        }

        // Muda a compra e o estoque juntos: se o estoque não puder acompanhar, a compra também não muda.
        private static async Task<int> MudarCompraAsync(string query, Compras compra, string observacao)
        {
            using var connection = new SqlConnection(_connectionString);
            await connection.OpenAsync();
            using var transaction = connection.BeginTransaction(); // Sem o Commit, tudo é desfeito.

            try
            {
                var result = await connection.ExecuteAsync(query, compra, transaction);
                if (result == 0) return 0;

                if (!await AcertarEstoqueAsync(connection, transaction, compra, observacao)) return -3;

                await transaction.CommitAsync();
                return result;
            }
            catch (SqlException ex) when (ex.Number == 547)
            {
                return -2;
            }
        }

        // O histórico não muda: a diferença entra como movimentação nova.
        private static async Task<bool> AcertarEstoqueAsync(SqlConnection connection, SqlTransaction transaction, Compras compra, string observacao)
        {
            // O que entrou no estoque por esta compra, já com os acertos anteriores.
            var entradas = (await connection.QueryAsync<MovimentacoesEstoque>(@"
                SELECT IdProduto, IdEstoque, IdFuncionarioSolicitador, IdFuncionarioAutenticador,
                       SUM(CASE WHEN IdTipoMovimentacaoEstoque = 1 THEN Quantidade ELSE -Quantidade END) AS Quantidade
                FROM MovimentacoesEstoque
                WHERE IdCompra = @IdCompra
                GROUP BY IdProduto, IdEstoque, IdFuncionarioSolicitador, IdFuncionarioAutenticador", compra, transaction)).AsList();

            if (entradas.Count == 0) return true; // Compra que só foi registrada, sem entrar no estoque.

            var diferencas = entradas.ToDictionary(e => e.IdProduto, e => -e.Quantidade);
            diferencas[compra.IdProduto] = diferencas.GetValueOrDefault(compra.IdProduto) + compra.Quantidade;

            foreach (var (idProduto, diferenca) in diferencas.Where(d => d.Value != 0))
            {
                var result = await MovimentacoesEstoqueRepository.GravarAsync(connection, transaction, new MovimentacoesEstoque
                {
                    IdCompra = compra.IdCompra,
                    IdEstoque = entradas[0].IdEstoque,
                    IdTipoMovimentacaoEstoque = diferenca > 0 ? 1 : 2,
                    IdFuncionarioSolicitador = entradas[0].IdFuncionarioSolicitador,
                    IdFuncionarioAutenticador = entradas[0].IdFuncionarioAutenticador,
                    IdProduto = idProduto,
                    Quantidade = Math.Abs(diferenca),
                    DataHora = DateTime.Now,
                    Observacao = observacao
                });
                if (result < 0) return false;
            }

            return true;
        }
    }
}
