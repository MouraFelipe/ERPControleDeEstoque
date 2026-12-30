# Testes com Robot Framework

O robô abre o ERP no navegador, entra com o Carlos e cadastra um produto. Os mesmos testes rodam no GitHub a cada PR.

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

Cada execução cadastra um produto novo, chamado "Produto do Robô" mais um número.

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
| `cadastro_produto.robot` | os testes |
