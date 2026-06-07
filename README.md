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
└── backend/
    └── ApiControleDeEstoque/
        └── ApiControleEstoque/      # API ASP.NET Core
```

---

## 🚀 Como Executar

### Backend (ASP.NET Core)
```bash
cd backend/ApiControleDeEstoque/ApiControleEstoque
dotnet run
# API disponível em http://localhost:5010
# Swagger em http://localhost:5010/swagger
```

> **Pré-requisito:** SQL Server Express com o banco `trabalhofinaldb` criado.

### Frontend (Flutter)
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
