USE trabalhofinaldb;
GO
-- Três compras antigas do produto TESTE-003: duas iguais que entraram no estoque e uma só registrada.
DECLARE @p BIGINT = (SELECT IdProduto FROM Produtos WHERE CodBarras = N'TESTE-003'), @f BIGINT = (SELECT TOP 1 IdFuncionario FROM Funcionarios), @fo BIGINT = (SELECT TOP 1 IdFornecedor FROM Fornecedores);
INSERT INTO Compras (IdFornecedor, IdProduto, Data, Quantidade) VALUES (@fo, @p, '2026-05-10T10:00:00', 7), (@fo, @p, '2026-05-10T10:00:00', 7), (@fo, @p, '2026-05-11T09:00:00', 9);
INSERT INTO MovimentacoesEstoque (IdEstoque, IdTipoMovimentacaoEstoque, IdFuncionarioSolicitador, IdFuncionarioAutenticador, IdProduto, Quantidade, DataHora, Descricao)
VALUES (2, 1, @f, @f, @p, 7, '2026-05-10T10:00:00', N'Entrada autom' + NCHAR(225) + N'tica por compra registrada'), (2, 1, @f, @f, @p, 7, '2026-05-10T10:00:00', N'Entrada autom' + NCHAR(225) + N'tica por compra registrada');
GO
