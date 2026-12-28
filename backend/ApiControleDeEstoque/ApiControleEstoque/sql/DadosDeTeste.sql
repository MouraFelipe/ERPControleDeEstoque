-- Dados de teste do ERP. Rode depois do CreatingSQL.sql.
-- So acrescenta o que falta: pode rodar mais de uma vez, e nao altera nem apaga nada.
-- Os textos estao sem acento para gravar igual no SSMS e no sqlcmd.
USE trabalhofinaldb;
GO
SET NOCOUNT ON;

-- A API usa estes numeros fixos: 1 e 4 somam no saldo, 2 e 3 diminuem.
SET IDENTITY_INSERT TiposMovimentacaoEstoque ON;
INSERT INTO TiposMovimentacaoEstoque (IdTipoMovimentacaoEstoque, Descricao)
SELECT v.Id, v.Descricao
FROM (VALUES (1, N'Entrada'), (2, N'Saida'), (3, N'Descarte'), (4, N'Entrada por ajuste')) v (Id, Descricao)
WHERE NOT EXISTS (SELECT 1 FROM TiposMovimentacaoEstoque t WHERE t.IdTipoMovimentacaoEstoque = v.Id);
SET IDENTITY_INSERT TiposMovimentacaoEstoque OFF;

SET IDENTITY_INSERT TiposEstoque ON;
INSERT INTO TiposEstoque (IdTipoEstoque, Descricao)
SELECT 1, N'Fisico' WHERE NOT EXISTS (SELECT 1 FROM TiposEstoque WHERE IdTipoEstoque = 1);
SET IDENTITY_INSERT TiposEstoque OFF;

-- O estoque 2 precisa existir: toda compra da entrada nele.
SET IDENTITY_INSERT Estoque ON;
INSERT INTO Estoque (IdEstoque, IdTipoEstoque, Descricao)
SELECT v.Id, 1, v.Descricao
FROM (VALUES (1, N'Loja'), (2, N'Deposito')) v (Id, Descricao)
WHERE NOT EXISTS (SELECT 1 FROM Estoque e WHERE e.IdEstoque = v.Id);
SET IDENTITY_INSERT Estoque OFF;

-- Usuario ficticio, so para teste.
INSERT INTO Funcionarios (Nome, Setor, Email, Senha)
SELECT N'Carlos Teste', N'Gestor', N'carlos@empresa.com', N'123456'
WHERE NOT EXISTS (SELECT 1 FROM Funcionarios WHERE Email = N'carlos@empresa.com');

INSERT INTO Fornecedores (CNPJ, Nome)
SELECT N'00.000.000/0001-91', N'Fornecedor Teste'
WHERE NOT EXISTS (SELECT 1 FROM Fornecedores WHERE CNPJ = N'00.000.000/0001-91');

INSERT INTO Produtos (CodBarras, Descricao)
SELECT v.CodBarras, v.Descricao
FROM (VALUES (N'TESTE-001', N'Cafe Teste 500g'), (N'TESTE-002', N'Arroz Teste 5kg'), (N'TESTE-003', N'Leite Teste 1L')) v (CodBarras, Descricao)
WHERE NOT EXISTS (SELECT 1 FROM Produtos p WHERE p.CodBarras = v.CodBarras);

-- Saldo inicial de 100 unidades na loja, so para produto de teste que ainda nao teve movimento.
INSERT INTO MovimentacoesEstoque
    (IdEstoque, IdTipoMovimentacaoEstoque, IdFuncionarioSolicitador, IdFuncionarioAutenticador, IdProduto, Quantidade, DataHora, Descricao)
SELECT 1, 1, f.IdFuncionario, f.IdFuncionario, p.IdProduto, 100, GETDATE(), N'Saldo inicial de teste'
FROM Produtos p
CROSS JOIN (SELECT TOP 1 IdFuncionario FROM Funcionarios WHERE Email = N'carlos@empresa.com' ORDER BY IdFuncionario) f
WHERE p.CodBarras IN (N'TESTE-001', N'TESTE-002', N'TESTE-003')
  AND NOT EXISTS (SELECT 1 FROM MovimentacoesEstoque m WHERE m.IdProduto = p.IdProduto);
GO
