using Dapper;
using Microsoft.Data.SqlClient;

namespace ApiControleEstoque.Repository
{
    public static class BancoRepository
    {
        // Um banco criado antes de a movimentação guardar o número da compra ganha a coluna aqui.
        // As entradas que já existem são ligadas às suas compras pelo produto, quantidade e data.
        public static async Task AtualizarAsync(string connectionString)
        {
            using var connection = new SqlConnection(connectionString);
            await connection.ExecuteAsync(@"
                IF COL_LENGTH('MovimentacoesEstoque', 'IdCompra') IS NULL
                BEGIN
                    ALTER TABLE MovimentacoesEstoque ADD IdCompra BIGINT NULL;

                    EXEC(N'
                        WITH Entradas AS (
                            SELECT IdCompra, IdProduto, Quantidade, DataHora,
                                   ROW_NUMBER() OVER (PARTITION BY IdProduto, Quantidade, DataHora ORDER BY IdMovimentacaoEstoque) AS Ordem
                            FROM MovimentacoesEstoque
                            WHERE Descricao = N''Entrada automática por compra registrada''
                        ),
                        Pedidos AS (
                            SELECT IdCompra, IdProduto, Quantidade, Data,
                                   ROW_NUMBER() OVER (PARTITION BY IdProduto, Quantidade, Data ORDER BY IdCompra) AS Ordem
                            FROM Compras
                        )
                        UPDATE e SET IdCompra = p.IdCompra
                        FROM Entradas e
                        INNER JOIN Pedidos p ON p.IdProduto = e.IdProduto AND p.Quantidade = e.Quantidade
                                            AND p.Data = e.DataHora AND p.Ordem = e.Ordem');
                END");
        }
    }
}
