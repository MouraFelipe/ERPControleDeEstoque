using System;
using System.Collections.Generic;
using System.Data;
using System.IO;
using System.Threading.Tasks;
using ApiControleEstoque.Models;
using ApiControleEstoque.Models.ViewModels;
using Dapper;
using Microsoft.Data.SqlClient;
using Microsoft.Extensions.Configuration;

namespace ApiControleEstoque.Repository
{
    public static class MovimentacoesEstoqueRepository
    {
        private static readonly string _connectionString;
        static MovimentacoesEstoqueRepository()
        {
            var config = new ConfigurationBuilder()
                .SetBasePath(Directory.GetCurrentDirectory())
                .AddJsonFile("appsettings.json")
                .Build();
            _connectionString = config.GetConnectionString("DefaultConnection") ?? "";
        }

        public static async Task<List<MovimentacoesEstoqueViewModel>> GetAllMovimentacoesAsync()
        {
            var query = @"
    SELECT 
        m.IdMovimentacaoEstoque,
        m.Quantidade,
        m.DataHora AS DataMovimentacao,
        t.Descricao AS TipoMovimentacao,
        te.Descricao AS TipoEstoqueNome,
        p.Descricao AS ProdutoNome,
        e.Descricao AS EstoqueNome,
        m.IdFuncionarioAutenticador,
        fs.Nome AS FuncionarioSolicitador,
        fa.Nome AS FuncionarioAutenticador,
        m.Descricao AS Observacao
    FROM MovimentacoesEstoque m
    INNER JOIN TiposMovimentacaoEstoque t ON m.IdTipoMovimentacaoEstoque = t.IdTipoMovimentacaoEstoque
    INNER JOIN Produtos p ON m.IdProduto = p.IdProduto
    INNER JOIN Estoque e ON m.IdEstoque = e.IdEstoque
    INNER JOIN TiposEstoque te ON e.IdTipoEstoque = te.IdTipoEstoque 
    INNER JOIN Funcionarios fs ON m.IdFuncionarioSolicitador = fs.IdFuncionario
    LEFT JOIN Funcionarios fa ON m.IdFuncionarioAutenticador = fa.IdFuncionario";


            using var connection = new SqlConnection(_connectionString);
            var list = await connection.QueryAsync<MovimentacoesEstoqueViewModel>(query);
            return list.AsList();
        }

        public static async Task<MovimentacoesEstoque?> GetByIdMovimentacaoAsync(long id)
        {
            if (id <= 0) return null;
            var query = "SELECT * FROM MovimentacoesEstoque WHERE IdMovimentacaoEstoque = @id";
            using var connection = new SqlConnection(_connectionString);
            return await connection.QueryFirstOrDefaultAsync<MovimentacoesEstoque>(query, new { id });
        }

        // Redundant search methods removed. Use SearchByFilterAsync below.

        public static async Task<List<MovimentacoesEstoqueViewModel>> SearchByFilterAsync(FiltroParaMovimentacaoEstoque filtro)
        {
            var query = @"
    SELECT 
        m.IdMovimentacaoEstoque,
        m.Quantidade,
        m.DataHora AS DataMovimentacao,
        t.Descricao AS TipoMovimentacao,
        p.Descricao AS ProdutoNome,
        te.Descricao AS TipoEstoqueNome,
        e.Descricao AS EstoqueNome,
        m.IdFuncionarioAutenticador,
        fs.Nome AS FuncionarioSolicitador,
        fa.Nome AS FuncionarioAutenticador
    FROM MovimentacoesEstoque m
    INNER JOIN TiposMovimentacaoEstoque t ON m.IdTipoMovimentacaoEstoque = t.IdTipoMovimentacaoEstoque
    INNER JOIN Produtos p ON m.IdProduto = p.IdProduto
    INNER JOIN Estoque e ON m.IdEstoque = e.IdEstoque
    INNER JOIN TiposEstoque te ON e.IdTipoEstoque = te.IdTipoEstoque 
    INNER JOIN Funcionarios fs ON m.IdFuncionarioSolicitador = fs.IdFuncionario
    LEFT JOIN Funcionarios fa ON m.IdFuncionarioAutenticador = fa.IdFuncionario
    WHERE (@DataInicio IS NULL OR m.DataHora >= @DataInicio)
      AND (@DataFim IS NULL OR m.DataHora <= @DataFim)
      AND (@IdProduto IS NULL OR m.IdProduto = @IdProduto)
      AND (@IdEstoque IS NULL OR m.IdEstoque = @IdEstoque)
      AND (@IdTipoMovimentacaoEstoque IS NULL OR m.IdTipoMovimentacaoEstoque = @IdTipoMovimentacaoEstoque)
    ORDER BY m.DataHora DESC";

            using var connection = new SqlConnection(_connectionString);
            var list = await connection.QueryAsync<MovimentacoesEstoqueViewModel>(query, new { 
                DataInicio = filtro.DataInicio, 
                DataFim = filtro.DataFim,
                IdProduto = filtro.IdProduto,
                IdEstoque = filtro.IdEstoque,
                IdTipoMovimentacaoEstoque = filtro.IdTipoMovimentacaoEstoque
            });
            return list.AsList();
        }

        public static async Task<int> CreateMovimentacaoAsync(MovimentacoesEstoque movimentacao)
        {
            if (movimentacao.IdEstoque <= 0 ||
                movimentacao.IdProduto <= 0 ||
                movimentacao.IdTipoMovimentacaoEstoque <= 0 ||
                movimentacao.IdFuncionarioSolicitador <= 0 ||
                movimentacao.IdFuncionarioAutenticador.GetValueOrDefault() <= 0 ||
                movimentacao.Quantidade <= 0)
                return -1;

            var idFuncionarioAutenticador = movimentacao.IdFuncionarioAutenticador.GetValueOrDefault();

            var validacao = await ValidarEntidadesMovimentacaoAsync(
                movimentacao.IdProduto,
                movimentacao.IdEstoque,
                null,
                movimentacao.IdFuncionarioSolicitador,
                idFuncionarioAutenticador,
                movimentacao.IdTipoMovimentacaoEstoque,
                movimentacao.SenhaFuncionarioAutenticador);

            if (validacao != 1) return validacao;

            var query = @"
                INSERT INTO MovimentacoesEstoque 
                (IdEstoque, IdTipoMovimentacaoEstoque, IdFuncionarioSolicitador, IdFuncionarioAutenticador, IdProduto, Quantidade, DataHora, Descricao)
                VALUES 
                (@IdEstoque, @IdTipoMovimentacaoEstoque, @IdFuncionarioSolicitador, @IdFuncionarioAutenticador, @IdProduto, @Quantidade, @DataHora, @Observacao)";

            using var connection = new SqlConnection(_connectionString);
            try
            {
                return await connection.ExecuteAsync(query, movimentacao);
            }
            catch (SqlException ex)
            {
                if (ex.Number == 547) return -11;
                throw;
            }
        }

        public static async Task<int> UpdateMovimentacaoAsync(MovimentacoesEstoque movimentacao)
        {
            if (movimentacao.IdMovimentacaoEstoque <= 0 || movimentacao.Quantidade <= 0) return -1;

            var query = @"
                UPDATE MovimentacoesEstoque SET 
                    IdEstoque = @IdEstoque, 
                    IdTipoMovimentacaoEstoque = @IdTipoMovimentacaoEstoque, 
                    IdFuncionarioSolicitador = @IdFuncionarioSolicitador, 
                    IdFuncionarioAutenticador = @IdFuncionarioAutenticador, 
                    IdProduto = @IdProduto, 
                    Quantidade = @Quantidade, 
                    DataHora = @DataHora, 
                    Descricao = @Observacao
                WHERE IdMovimentacaoEstoque = @IdMovimentacaoEstoque";

            using var connection = new SqlConnection(_connectionString);
            try
            {
                return await connection.ExecuteAsync(query, movimentacao);
            }
            catch (SqlException ex)
            {
                if (ex.Number == 547) return -2;
                throw;
            }
        }

        public static async Task<int> DeleteMovimentacaoAsync(long id)
        {
            if (id <= 0) return 0;
            var query = "DELETE FROM MovimentacoesEstoque WHERE IdMovimentacaoEstoque = @Id";
            using var connection = new SqlConnection(_connectionString);
            return await connection.ExecuteAsync(query, new { Id = id });
        }

        public static async Task<long> ObterQuantidadeDisponivelAsync(long idProduto, long idEstoque)
        {
            var query = @"
                SELECT 
                    ISNULL(SUM(CASE WHEN IdTipoMovimentacaoEstoque IN (1, 4) THEN Quantidade ELSE 0 END), 0) - 
                    ISNULL(SUM(CASE WHEN IdTipoMovimentacaoEstoque IN (2, 3) THEN Quantidade ELSE 0 END), 0)
                FROM MovimentacoesEstoque
                WHERE IdProduto = @idProduto AND IdEstoque = @idEstoque";

            using var connection = new SqlConnection(_connectionString);
            return (long)(await connection.ExecuteScalarAsync<decimal?>(query, new { idProduto, idEstoque }) ?? 0);
        }

        private static async Task<int> ValidarEntidadesMovimentacaoAsync(
            long idProduto,
            long idEstoque,
            long? idEstoqueDestino,
            long idFuncionarioSolicitador,
            long idFuncionarioAutenticador,
            long? idTipoMovimentacaoEstoque,
            string senhaFuncionarioAutenticador)
        {
            if (await ProdutosRepository.GetByIdAsync(idProduto) == null) return -4;
            if (await EstoqueRepository.GetByIdAsync(idEstoque) == null) return -5;
            if (idEstoqueDestino.HasValue && await EstoqueRepository.GetByIdAsync(idEstoqueDestino.Value) == null) return -6;
            if (await FuncionariosRepository.GetByIdFuncionarioAsync(idFuncionarioSolicitador) == null) return -7;
            if (await FuncionariosRepository.GetByIdFuncionarioAsync(idFuncionarioAutenticador) == null) return -8;
            if (idTipoMovimentacaoEstoque.HasValue &&
                await TiposMovimentacaoEstoqueRepository.GetTiposMovimentacaoEstoqueByIdAsync(idTipoMovimentacaoEstoque.Value) == null)
                return -10;
            if (!await AuthRepository.ValidarSenhaFuncionarioAsync(idFuncionarioAutenticador, senhaFuncionarioAutenticador)) return -9;

            return 1;
        }

        public static async Task<int> VenderOuDescartarAsync(MovimentacaoProdutoRequest request, int idTipoEspecifico)
        {
            if (request.IdProduto <= 0 ||
                request.IdEstoque <= 0 ||
                request.IdFuncionarioSolicitador <= 0 ||
                request.IdFuncionarioAutenticador <= 0 ||
                request.Quantidade <= 0)
                return -1;

            var validacao = await ValidarEntidadesMovimentacaoAsync(
                request.IdProduto,
                request.IdEstoque,
                null,
                request.IdFuncionarioSolicitador,
                request.IdFuncionarioAutenticador,
                idTipoEspecifico,
                request.SenhaFuncionarioAutenticador);

            if (validacao != 1) return validacao;
            
            var qtdDisp = await ObterQuantidadeDisponivelAsync(request.IdProduto, request.IdEstoque);
            if (request.Quantidade > qtdDisp) return -2; // Saldo insuficiente

            var query = @"
                INSERT INTO MovimentacoesEstoque 
                (IdEstoque, IdTipoMovimentacaoEstoque, IdFuncionarioSolicitador, IdFuncionarioAutenticador, IdProduto, Quantidade, DataHora, Descricao)
                VALUES 
                (@IdEstoque, @IdTipoMovimentacaoEstoque, @IdFuncionarioSolicitador, @IdFuncionarioAutenticador, @IdProduto, @Quantidade, @DataHora, @Descricao)";

            using var connection = new SqlConnection(_connectionString);
            try
            {
                return await connection.ExecuteAsync(query, new {
                    IdEstoque = request.IdEstoque,
                    IdTipoMovimentacaoEstoque = idTipoEspecifico,
                    IdFuncionarioSolicitador = request.IdFuncionarioSolicitador,
                    IdFuncionarioAutenticador = request.IdFuncionarioAutenticador,
                    IdProduto = request.IdProduto,
                    Quantidade = request.Quantidade,
                    DataHora = DateTime.Now,
                    Descricao = request.Observacao ?? ""
                });
            }
            catch (SqlException ex)
            {
                if (ex.Number == 547) return -11;
                throw;
            }
        }

        public static async Task<int> TransferirAsync(TransferenciaEstoqueRequest request)
        {
            if (request.IdProduto <= 0 ||
                request.IdEstoqueOrigem <= 0 ||
                request.IdEstoqueDestino <= 0 ||
                request.IdFuncionarioSolicitador <= 0 ||
                request.IdFuncionarioAutenticador <= 0 ||
                request.Quantidade <= 0)
                return -1;
            if (request.IdEstoqueOrigem == request.IdEstoqueDestino) return -3;

            var validacao = await ValidarEntidadesMovimentacaoAsync(
                request.IdProduto,
                request.IdEstoqueOrigem,
                request.IdEstoqueDestino,
                request.IdFuncionarioSolicitador,
                request.IdFuncionarioAutenticador,
                null,
                request.SenhaFuncionarioAutenticador);

            if (validacao != 1) return validacao;

            var qtdDisp = await ObterQuantidadeDisponivelAsync(request.IdProduto, request.IdEstoqueOrigem);
            if (request.Quantidade > qtdDisp) return -2;

            using var connection = new SqlConnection(_connectionString);
            await connection.OpenAsync();
            using var transaction = connection.BeginTransaction();

            try
            {
                var query = @"
                    INSERT INTO MovimentacoesEstoque (IdEstoque, IdTipoMovimentacaoEstoque, IdFuncionarioSolicitador, IdFuncionarioAutenticador, IdProduto, Quantidade, DataHora, Descricao)
                    VALUES (@IdEstoque, @IdTipoMovimentacaoEstoque, @IdFuncionarioSolicitador, @IdFuncionarioAutenticador, @IdProduto, @Quantidade, @DataHora, @Descricao)";

                // Saída (ID 2 = Saída Padrão)
                await connection.ExecuteAsync(query, new { 
                    IdEstoque = request.IdEstoqueOrigem, 
                    IdTipoMovimentacaoEstoque = 2, 
                    IdFuncionarioSolicitador = request.IdFuncionarioSolicitador, 
                    request.IdFuncionarioAutenticador,
                    IdProduto = request.IdProduto, 
                    Quantidade = request.Quantidade, 
                    DataHora = DateTime.Now,
                    Descricao = !string.IsNullOrWhiteSpace(request.Observacao) ? request.Observacao : $"Transferência para {request.IdEstoqueDestino}."
                }, transaction: transaction);

                // Entrada (ID 1 = Entrada Padrão)
                await connection.ExecuteAsync(query, new { 
                    IdEstoque = request.IdEstoqueDestino, 
                    IdTipoMovimentacaoEstoque = 1, 
                    IdFuncionarioSolicitador = request.IdFuncionarioSolicitador, 
                    request.IdFuncionarioAutenticador,
                    IdProduto = request.IdProduto, 
                    Quantidade = request.Quantidade, 
                    DataHora = DateTime.Now,
                    Descricao = !string.IsNullOrWhiteSpace(request.Observacao) ? request.Observacao : $"Transferência de {request.IdEstoqueOrigem}."
                }, transaction: transaction);

                await transaction.CommitAsync();
                return 1;
            }
            catch (SqlException ex)
            {
                await transaction.RollbackAsync();
                if (ex.Number == 547) return -11; // Constraint FK
                throw;
            }
            catch (Exception)
            {
                await transaction.RollbackAsync();
                throw;
            }
        }
    }
}
