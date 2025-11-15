## Arquitetura da API

### Visão Geral

A API será construída com NestJS adotando uma organização modular para favorecer manutenção, escalabilidade e separação de responsabilidades. Cada domínio da aplicação (autenticação, clientes, catálogos, produtos, integrações com fornecedores) será encapsulado em um módulo próprio, expondo apenas o necessário para outros módulos via interfaces bem definidas.

### Módulos Principais

- **CoreModule**: agrega configurações globais (logging, configuração centralizada, filtros de exceção, interceptors de resposta, inicialização de multitenancy) e registra os provedores compartilhados.
- **AuthModule**: gerencia autenticação (JWT com refresh tokens), autorização baseada em perfis e guarda lógica de segurança (hash de senhas, recuperação de credenciais, políticas de CORS).
- **ClientsModule**: implementa funcionalidades whitelabel, mantendo o cadastro de clientes, suas URLs, temas e parâmetros específicos. Fornece serviços para resolução do cliente atual a partir do host da requisição, integrando com o middleware de multitenancy.
- **CatalogModule**: compõe o catálogo consolidado, realizando agregação de produtos de fornecedores, normalização de dados e regras de filtragem/paginação. Depende de `SuppliersModule` para sincronizações.
- **SuppliersModule**: encapsula integrações externas com os fornecedores, controla mapeamentos de entidades, fallback e tolerância a falhas (timeouts, retries, circuit breaker) e expõe portas para importação assíncrona ou sob demanda.
- **UsersModule**: centraliza gerenciamento de usuários internos do painel administrativo, perfis e auditoria.
- **OrdersModule** (opcional futuro): preparado para evoluções que incluam carrinho, checkout e pedidos, mantendo coesão com a estratégia modular.

### Multicliente (Whitelabel)

- Middleware inicial identifica o cliente via domínio/subdomínio e injeta o contexto em `RequestContext`.
- Repositórios e serviços consumem o contexto do cliente para filtrar dados e aplicar regras de negócio específicas.
- Configurações de tema, catálogo habilitado e integrações ativas ficam parametrizadas por cliente e acessíveis através do `ClientsService`.
- Permite extensão para isolamento completo por banco (schema por cliente) caso a solução cresça, mantendo a camada de acesso a dados abstrata.

### Camadas e Fluxo de Dados

- **Controller**: recebe requisições HTTP, valida parâmetros (pipes), delega aos casos de uso e traduz respostas em DTOs.
- **Use Cases / Services**: encapsulam regras de negócio, orquestram integrações e gerenciam transações. Não conhecem detalhes de persistência.
- **Adapters / Repositórios**: implementam contratos definidos nos serviços usando Prisma/TypeORM. Permitem trocar tecnologia de banco sem alterar camada superior.
- **DTOs & Mappers**: garantem contratos explícitos via classes validadas (class-validator) e mapeamentos entre entidades internas e payloads externos.

### Persistência e Dados

- Banco relacional (PostgreSQL) para garantir consistência de clientes, usuários e catálogo consolidado.
- Tabelas principais: `clients`, `users`, `client_settings`, `products`, `product_variants`, `suppliers`, `supplier_products`, `client_product_visibility`.
- Migrations versionadas controlam evolução do esquema. As seeds geram dados mínimos para clientes e produtos base.

### Sincronização de Produtos

- Scheduler (`@nestjs/schedule`) dispara rotinas periódicas para importar dados dos fornecedores.
- Fila assíncrona (BullMQ + Redis) processa normalização e enriquecimento, evitando bloquear requisições.
- Monitoramento registra falhas de sincronização e reprocessa lotes automaticamente.

### Segurança

- Autenticação com JWT (access e refresh tokens separados, expiração curta para access).
- Guardas de rota verificam permissões com base em roles e claims específicas do cliente.
- Rate limiting por cliente, logs de auditoria e armazenamento de senhas com bcrypt.
- Sanitização de entrada e validação forte para evitar injeções e inconsistências.

### Observabilidade

- Logging estruturado (pino ou Winston) enriquecido com ID de correlação e contexto do cliente.
- Métricas Prometheus (latência, throughput, falhas de fornecedores, consumo de fila).
- Integração com sistema de tracing distribuído (OpenTelemetry) para monitorar chamadas externas.

### Testes e Qualidade

- Testes unitários para serviços e pipes com Jest e mocks das integrações.
- Testes de contrato para endpoints críticos usando pactos ou supertest.
- Testes end-to-end simulam fluxo whitelabel (clientes diferentes, catálogos distintos).
- Pipeline CI roda lint, testes unitários e cobertura mínima configurada.

### Deploy e Configuração

- Contêiner Docker multi-stage: build NestJS e runtime Node minimal.
- Variáveis de ambiente centralizadas via `ConfigModule`, com validação (class-validator) no bootstrap.
- Deploy em Kubernetes ou ECS com auto scaling baseado em CPU/latência. ConfigMaps/Secrets controlam dados sensíveis.
- Estrutura pronta para blue/green deployment, health checks e readiness probes.

### Documentação e Consumibilidade

- Swagger automático com versionamento de endpoints por cliente quando necessário.
- Coleção Postman/Insomnia acompanhando documentação.
- DER e diagramas de sequência mantidos na pasta `docs/`.
