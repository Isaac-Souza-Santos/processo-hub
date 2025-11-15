## Whitelabel Commerce API (Backend)

API construída em NestJS para atender o e-commerce whitelabel do desafio. Ela entrega autenticação JWT com refresh seguro, resolução de clientes por domínio, catálogo consolidado das fontes externas e documentação interativa.

### Tecnologias

- NestJS 11 + TypeScript
- Prisma ORM (SQLite local por padrão)
- Passport/JWT + bcrypt
- Swagger (`/docs`) para documentação dinâmica

### Como executar

```bash
cd backend
npm install
npm run db:generate     # gera cliente Prisma
npm run start:dev       # servidor em http://localhost:3000
```

- Se preferir, ajuste `DATABASE_URL` no `.env` antes de iniciar.
- A documentação Swagger fica disponível em `http://localhost:3000/docs`.

### Scripts úteis

- `npm run test` / `npm run test:e2e`
- `npm run db:migrate` aplica migrations em ambientes produtivos.
- `npm run db:studio` abre o Prisma Studio para inspecionar dados.

### Estrutura principal

- `src/core`: configuração global (env, validação, pipes).
- `src/database`: PrismaService + seeder automático.
- `src/auth`: login, refresh e endpoint `me`.
- `src/clients`: clientes whitelabel + middleware de contexto.
- `src/catalog`: união/filtragem dos produtos dos fornecedores.
- `src/suppliers`: integrações HTTP com fornecedores oficiais.

### Documentação adicional

- Coleção Postman: `docs/postman/whitelabel-api.postman_collection.json`.
- DER simplificado: `docs/der.md`.

### Usuários de teste

Use estas credenciais para acessar o ambiente local:

- `carlos.manager@example.com` / `Manager#123` (Devnology/Brazil Store)
- `helena.admin@example.com` / `Admin#123` (In8/Europe Store)

### Fluxo whitelabel

1. Middleware resolve o cliente pelo `host` e disponibiliza em `request.client`.
2. Catálogo lê contexto (ou query `clientId`) para respeitar fornecedores habilitados.
3. Autenticação retorna tokens com contexto de clientes e roles.
4. Refresh tokens são rotacionados e armazenados com hash no banco.

### Variáveis de ambiente

| Variável                 | Descrição                         | Default             |
| ------------------------ | --------------------------------- | ------------------- |
| `PORT`                   | Porta HTTP                        | `3000`              |
| `DATABASE_URL`           | Conexão Prisma                    | `file:./dev.db`     |
| `JWT_ACCESS_SECRET`      | Segredo JWT access                | `change-me-access`  |
| `JWT_REFRESH_SECRET`     | Segredo JWT refresh               | `change-me-refresh` |
| `JWT_ACCESS_EXPIRES_IN`  | Expiração access token            | `15m`               |
| `JWT_REFRESH_EXPIRES_IN` | Expiração refresh token           | `7d`                |
| `BCRYPT_SALT_ROUNDS`     | Fator de custo para hashing       | `10`                |
| `SUPPLIERS_BRAZIL_URL`   | Endpoint do fornecedor brasileiro | mock oficial        |
| `SUPPLIERS_EUROPE_URL`   | Endpoint do fornecedor europeu    | mock oficial        |

### Próximos passos sugeridos

- Persistir catálogo normalizado (tabelas de produtos) se houver necessidade de cache/relatórios.
- Adicionar métricas e logs estruturados para observabilidade.
- Containerizar (`Dockerfile`/`docker-compose`) e preparar pipeline CI.
