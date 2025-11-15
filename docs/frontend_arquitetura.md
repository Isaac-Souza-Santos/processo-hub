## Arquitetura do Frontend

### Visão Geral

O frontend foi construído com Flutter para suportar multiplataforma (web e desktop), seguindo uma arquitetura limpa e modular baseada em Riverpod para gerenciamento de estado. A aplicação implementa o padrão whitelabel, permitindo que múltiplos clientes utilizem o mesmo código-fonte com temas e configurações distintas baseadas no domínio de acesso.

### Tecnologias Principais

- **Flutter 3.22+**: Framework multiplataforma para web e desktop
- **Riverpod 2.5+**: Gerenciamento de estado reativo e injeção de dependências
- **GoRouter 17.0+**: Navegação declarativa e baseada em rotas
- **Dio 5.9+**: Cliente HTTP para comunicação com a API
- **Flutter Secure Storage**: Armazenamento seguro de tokens de autenticação
- **Google Fonts**: Tipografia Poppins via `google_fonts`

### Estrutura de Diretórios

```
lib/
├── app.dart                 # Widget raiz da aplicação
├── app_router.dart         # Configuração de rotas com GoRouter
├── bootstrap.dart          # Inicialização e resolução de cliente whitelabel
├── main.dart               # Entry point da aplicação
├── core/                   # Módulos compartilhados
│   ├── config/            # Configurações da aplicação
│   ├── network/           # Cliente HTTP (Dio) e interceptors
│   └── theme/             # Sistema de temas whitelabel
└── features/              # Módulos de funcionalidades
    ├── auth/              # Autenticação
    │   ├── application/   # Controllers/StateNotifiers
    │   ├── data/          # Repositories e APIs
    │   └── presentation/  # Telas e widgets
    └── catalog/           # Catálogo de produtos
        ├── application/   # Controllers/StateNotifiers
        ├── data/          # Repositories e APIs
        ├── domain/        # Modelos de domínio
        └── presentation/  # Telas e widgets
```

### Padrão de Arquitetura

A aplicação segue o padrão **Clean Architecture** com separação clara de responsabilidades:

#### 1. **Presentation Layer** (`presentation/`)

- Widgets da UI (telas, componentes)
- Responsável apenas pela apresentação visual
- Consome providers do Riverpod para obter estado

#### 2. **Application Layer** (`application/`)

- StateNotifiers/Controllers que gerenciam estado da feature
- Lógica de negócio específica da UI
- Coordenação entre repositories e presentation

#### 3. **Data Layer** (`data/`)

- Repositories que abstraem fontes de dados
- APIs clientes que fazem chamadas HTTP
- Mapeamento entre modelos de API e modelos de domínio

#### 4. **Domain Layer** (`domain/`)

- Modelos de domínio puros (classes, enums)
- Regras de negócio independentes de frameworks
- Contratos/interfaces que os repositories implementam

### Gerenciamento de Estado com Riverpod

O estado da aplicação é gerenciado através de **Providers** do Riverpod, seguindo os princípios:

- **Stateless**: Widgets são preferencialmente stateless, consumindo providers
- **Reatividade**: Mudanças de estado propagam automaticamente para widgets dependentes
- **Composição**: Providers podem depender de outros providers
- **Testabilidade**: Fácil de mockar e testar isoladamente

Exemplo de hierarquia de providers:

```
appConfigProvider (config global)
  └─> dioProvider (cliente HTTP)
       └─> catalogApiProvider
            └─> catalogRepositoryProvider
                 └─> catalogControllerProvider
                      └─> catalogState (state observável)
```

### Sistema de Temas Whitelabel

O sistema de temas permite que diferentes clientes tenham identidades visuais distintas baseadas no domínio de acesso:

#### Resolução de Cliente

1. **Bootstrap** (`bootstrap.dart`):

   - Lê o host atual da URL (`Uri.base.host`)
   - Mapeia hosts para `clientId` através de um mapa estático
   - Suporta hosts com porta (ex: `devnology.local:8000`)
   - Fallback para cliente padrão (`brazil-store`)

2. **Temas por Cliente** (`core/theme/app_theme.dart`):
   - Cada cliente tem um `ClientTheme` com cores primárias e secundárias
   - Temas são definidos estaticamente no código
   - Suporte a modo claro e escuro
   - Integração com Google Fonts (Poppins)

#### Configuração Atual

- **brazil-store** (Devnology):
  - Cor primária: Verde (`#0F9D58`)
  - Cor secundária: Verde claro (`#A5D6A7`)
  - Modo: Claro
- **europe-store** (In8):
  - Cor primária: Roxo (`#7C3AED`)
  - Cor secundária: Roxo escuro (`#5B21B6`)
  - Modo: Escuro

### Navegação com GoRouter

A navegação é declarativa e baseada em rotas:

- `/login`: Tela de autenticação
- `/catalog`: Tela de catálogo de produtos (protegida)
- Redirecionamento automático baseado em estado de autenticação
- Guards de rota verificam tokens armazenados

### Autenticação

#### Fluxo de Login

1. Usuário insere credenciais na `LoginPage`
2. `AuthController` chama `AuthRepository`
3. Repository faz POST para `/auth/login`
4. Resposta contém `accessToken` e `refreshToken`
5. Tokens são armazenados em `FlutterSecureStorage`
6. Estado de autenticação é atualizado
7. Router redireciona para `/catalog`

#### Gerenciamento de Tokens

- **Access Token**: Enviado no header `Authorization: Bearer <token>` para requisições autenticadas
- **Refresh Token**: Usado para renovar access token quando expira
- **Armazenamento**: Tokens são criptografados em `FlutterSecureStorage`
- **Renovação**: Implementada via interceptor ou manual antes de requisições

### Catálogo de Produtos

#### Fluxo de Dados

1. **CatalogController** gerencia estado (loading, produtos, filtros)
2. **CatalogRepository** abstrai chamadas à API
3. **CatalogApi** faz GET para `/catalog/products` com query parameters
4. Resposta é mapeada para modelos de domínio (`Product`)
5. Estado é atualizado e UI reativa automaticamente

#### Filtros Disponíveis

- **Busca por texto**: Filtra por nome/descrição do produto
- **Fornecedor**: Filtra por `brazil` ou `europe`
- **Paginação**: Controlada por `page` e `pageSize`
- **Cliente**: Sempre enviado via `clientId` (resolvido pelo whitelabel)

#### Integração com API

- **Nunca chama diretamente** as APIs dos fornecedores
- **Sempre usa** o endpoint `/catalog/products` da API própria
- API própria consolida e filtra produtos dos fornecedores

### Network Layer

#### Configuração Dio

- Base URL configurável via `AppConfig`
- Timeouts configurados (connect: 10s, receive: 15s)
- Headers padrão: `Content-Type: application/json`
- Interceptors podem ser adicionados para:
  - Autenticação automática (Bearer token)
  - Logging de requisições
  - Tratamento de erros global
  - Refresh token automático

### Persistência Local

- **Flutter Secure Storage**: Tokens de autenticação (criptografado)
- **Shared Preferences**: Configurações opcionais do usuário (se necessário)

### Testes

- **Unit Tests**: Para controllers, repositories e serviços
- **Widget Tests**: Para componentes de UI
- **Integration Tests**: Para fluxos completos (login → catálogo)

### Desenvolvimento e Build

#### Web

```bash
flutter run -d chrome --web-port 8000
```

#### Desktop (Windows)

```bash
flutter run -d windows
```

#### Build para Produção

```bash
flutter build web --release
flutter build windows --release
```

### Considerações de Whitelabel

1. **Host Resolution**: A aplicação resolve o cliente baseado no host atual
2. **Configuração Dinâmica**: Futuramente, temas podem ser buscados da API
3. **Isolamento**: Cada cliente vê apenas produtos dos fornecedores permitidos
4. **Branding**: Logos e assets podem ser específicos por cliente

### Próximos Passos Sugeridos

- [ ] Implementar cache de produtos local (Hive/Sembast)
- [ ] Adicionar interceptor para refresh token automático
- [ ] Implementar offline-first com sincronização
- [ ] Adicionar analytics e tracking de eventos
- [ ] Implementar testes E2E com integration_test
- [ ] Adicionar internacionalização (i18n)
- [ ] Otimizar bundle size para web
- [ ] Implementar lazy loading de imagens
- [ ] Adicionar suporte a PWA (Progressive Web App)
