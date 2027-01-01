# 📦 ERP Controle de Estoque

Sistema completo de gerenciamento de estoque, composto por:

- **Frontend:** Aplicativo Flutter (mobile/web/desktop)
- **Backend:** API RESTful em ASP.NET Core (.NET 8) com SQL Server

---

## 🗂️ Estrutura do Repositório

```
ERPControleDeEstoque/
├── frontend/
│   └── ControleEstoque/
│       └── flutter_application_1/   # App Flutter
├── backend/
│   └── ApiControleDeEstoque/
│       └── ApiControleEstoque/      # API ASP.NET Core
└── testes-robot/                    # Testes com Robot Framework
```

---

## 🤖 Testes automáticos

[![Testes com Robot](https://github.com/MouraFelipe/ERPControleDeEstoque/actions/workflows/testes-robot.yml/badge.svg)](https://github.com/MouraFelipe/ERPControleDeEstoque/actions/workflows/testes-robot.yml)

Um robô feito com **Robot Framework** testa o sistema de dois jeitos:

- **Na tela:** abre o navegador, faz o login e cadastra um produto.
- **Nas regras do estoque:** compra, vende e transfere pela API e confere o saldo.

### O que os testes acharam

Cinco erros. Para cada um, primeiro veio o teste que falha, depois a correção.

| O erro | O que o teste disse | Como ficou |
|---|---|---|
| Dava para tirar do estoque mais do que havia | O sistema deveria recusar, mas aceitou | Saída maior que o saldo é recusada |
| Mudar ou excluir uma compra não mexia no estoque | O saldo no depósito deveria ser 8, mas o sistema mostra 5 | O estoque acompanha a compra |
| Qualquer funcionário autorizava uma movimentação | O sistema deveria recusar, mas aceitou | Só gestor autoriza |
| Duas vendas no mesmo instante passavam do saldo | Só havia saldo para 1 venda, mas 2 passaram | A segunda espera a primeira terminar |
| A API mostrava a senha dos funcionários | Dá para ver a senha de Carlos Teste | A senha não sai mais pela API |

Veja as duas execuções: [antes, com 7 testes falhando](https://github.com/MouraFelipe/ERPControleDeEstoque/actions/runs/53192459907), e [depois, com tudo passando](https://github.com/MouraFelipe/ERPControleDeEstoque/actions/runs/53192490183).

Para rodar no seu computador, veja [testes-robot](testes-robot/README.md).

---

## 🚀 Como Executar

### Modo simples: um .exe só, abre no navegador

Depois de ter o Flutter e o .NET 8 SDK instalados pelo menos uma vez, rode:

```bash
gerar-exe.bat
```

Isso gera o build web do Flutter, copia pra dentro da API e publica tudo numa
pasta `dist\` (o `ApiControleEstoque.exe` + a pasta `wwwroot` e o
`appsettings.json` ao lado dele — não apague esses, eles precisam ficar
juntos). A partir daí, pra usar o sistema no dia a dia basta dar dois cliques
no `.exe`: ele sobe a API e o app juntos na mesma porta e já abre sozinho em
`http://localhost:5010` — sem precisar do Flutter ou do .NET SDK instalados
na máquina que só vai *usar* o sistema.

> **Pré-requisito (sempre):** SQL Server Express rodando com o banco
> `trabalhofinaldb`. Para criar, rode `CreatingSQL.sql` e, para ter dados de
> exemplo, `DadosDeTeste.sql`. Os dois ficam em
> `backend/ApiControleDeEstoque/ApiControleEstoque/sql`.
>
> Rode `gerar-exe.bat` de novo sempre que mudar algo no front ou no back.

### Modo desenvolvimento (separado)

#### Backend (ASP.NET Core)
```bash
cd backend/ApiControleDeEstoque/ApiControleEstoque
dotnet run
# API disponível em http://localhost:5010
# Swagger em http://localhost:5010/swagger
```

#### Frontend (Flutter)
```bash
cd frontend/ControleEstoque/flutter_application_1
flutter pub get
flutter run -d chrome   # Web
flutter run -d windows  # Windows (requer Visual Studio com C++ workload)
```

---

## 🛠️ Tecnologias

| Camada | Tecnologia |
|---|---|
| Frontend | Flutter 3.x + Dart 3.x |
| Roteamento | go_router |
| HTTP Client | Dio |
| Serialização | json_serializable |
| Charts | fl_chart |
| Backend | ASP.NET Core (.NET 8) |
| ORM/Queries | Dapper |
| Banco de Dados | SQL Server Express |
| Documentação API | Swagger (Swashbuckle) |
