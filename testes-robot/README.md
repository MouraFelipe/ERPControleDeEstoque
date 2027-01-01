# Testes com Robot Framework

O robô testa o ERP de dois jeitos:

- **Na tela:** abre o navegador, entra com o Carlos e cadastra um produto.
- **Nas regras do estoque:** compra, vende e transfere pela API e confere o saldo. É rápido, porque não abre o navegador.

Os mesmos testes rodam no GitHub a cada mudança.

## Rodar no seu computador

1. No SQL Server, rode `sql/CreatingSQL.sql` (só na primeira vez) e depois `sql/DadosDeTeste.sql`. O segundo só acrescenta o que falta. Os dois ficam em `backend/ApiControleDeEstoque/ApiControleEstoque`.
2. Na raiz do projeto, rode `gerar-exe.bat` e abra `dist\ApiControleEstoque.exe`.
3. Instale o Robot, só na primeira vez:

   ```
   pip install -r testes-robot/requirements.txt
   rfbrowser init chromium
   ```

4. Rode vendo o robô trabalhar:

   ```
   robot --outputdir resultados --variable SEM_TELA:False testes-robot
   ```

Com o Perseu instalado, troque o último comando por `python -m perseu rodar testes-robot`.

Para rodar só as regras do estoque, acrescente `--include estoque`.

Use um banco de teste: cada execução deixa nele produtos chamados "Produto do Robô" mais um número, com compras e vendas, e funcionários chamados "Teste Vendas".

## Usuário de teste

`carlos@empresa.com`, senha `123456`. É fictício e serve só para teste.

## Como o robô enxerga o Flutter

O Flutter desenha a tela, e o robô só acha o que tem identificador. Para automatizar um campo ou botão novo, coloque o identificador no código Dart:

```dart
Semantics(
  identifier: 'produto-salvar',
  child: ElevatedButton(...),
)
```

E use no teste:

```robotframework
Clicar No Flutter       produto-salvar
Preencher No Flutter    produto-descricao    Café 500g
```

| Arquivo | O que tem |
|---|---|
| `recursos/flutter.resource` | palavras-chave para qualquer tela em Flutter Web |
| `recursos/erp.resource` | passos deste ERP: entrar, cadastrar, pesquisar |
| `recursos/estoque.resource` | passos do estoque, direto na API: comprar, vender, conferir o saldo |
| `recursos/juntos.py` | vários caixas vendendo no mesmo instante |
| `cadastro_produto.robot` | os testes da tela |
| `regras_de_estoque.robot` | os testes do estoque |
