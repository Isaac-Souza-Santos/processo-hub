## Whitelabel Commerce – Devnology Process 2025

Pequeno ecossistema construído para o processo seletivo: uma API em NestJS e um app Flutter (web/desktop) que consomem fornecedores externos e expõem um e-commerce whitelabel com múltiplos clientes.

### Estrutura

```
.
├── backend/   # NestJS + Prisma + Swagger
├── frontend/  # Flutter (web/desktop) + Riverpod + dio
└── docs/      # DER, Postman e documentação de arquitetura
```

### Requisitos

- Node.js 20 / npm
- Flutter 3.22+ com SDK instalado (desktop/web)
- Banco SQLite local (gera `backend/prisma/dev.db`)

### Backend

```bash
cd backend
npm install
npm run db:generate   # prisma client
npm run start:dev     # http://localhost:3000
```

- Swagger: `http://localhost:3000/docs`
- Arquivo `.env` opcional – ver variáveis no `backend/README.md`

  - `carlos.manager@example.com` / `Manager#123` (Devnology/Brazil Store)
  - `helena.admin@example.com` / `Admin#123` (In8/Europe Store)

### Frontend

```bash
cd frontend
flutter pub get
flutter run -d chrome   # ou windows
```

Para simular whitelabel pelo host, crie entradas em `/etc/hosts` ou `C:\Windows\System32\drivers\etc\hosts`:

```
127.0.0.1 devnology.local
127.0.0.1 in8.local
```

Depois acesse:

- `http://devnology.local:8000` → tema verde, catálogo Brasil
- `http://in8.local:8000` → tema roxo, catálogo Europa

### Funcionalidades principais

- Login + refresh tokens (hash em banco)
- Resolução de cliente por host e cabeçalho
- Catálogo com filtros, fornecedores mockados e normalização de preço
- Whitelabel completo (tema, gradientes, sugestão de produtos removida opcionalmente)
- Coleção Postman, DER e documentação técnica em `docs/`

### Tests

- Backend: `npm run test`, `npm run test:e2e`
- Frontend: `flutter analyze`, `flutter test`

### Observações

- Produtos são agregados dinamicamente dos mocks públicos (`mockapi.io`). O serviço normaliza valores mesmo quando vêm em string.
- Projeto usa Google Fonts (Poppins) via `google_fonts` – sem assets locais.
- Login web tem gradiente customizado e botão flutuante; catálogo removeu sugestões a pedido.

Qualquer dúvida, consulte os READMEs específicos ou a documentação em `docs/api_arquitetura.md`.
