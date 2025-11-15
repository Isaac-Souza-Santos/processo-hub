# Frontend - Whitelabel Commerce

Aplicação Flutter (web/desktop) para o e-commerce whitelabel do processo seletivo Devnology 2025.

## Tecnologias

- Flutter 3.22+
- Riverpod 2.5+ (gerenciamento de estado)
- GoRouter 17.0+ (navegação)
- Dio 5.9+ (cliente HTTP)
- Flutter Secure Storage (armazenamento seguro)
- Google Fonts (Poppins)

## Como executar

```bash
cd frontend
flutter pub get
flutter run -d chrome --web-port 8000   # Web
# ou
flutter run -d windows                   # Desktop Windows
```

## Whitelabel

Para simular diferentes clientes, configure entradas no arquivo de hosts:

### Windows

Edite `C:\Windows\System32\drivers\etc\hosts`:

```
127.0.0.1 devnology.local
127.0.0.1 in8.local
```

### Linux/Mac

Edite `/etc/hosts`:

```
127.0.0.1 devnology.local
127.0.0.1 in8.local
```

Depois acesse:

- `http://devnology.local:8000` → tema verde (Brazil Store)
- `http://in8.local:8000` → tema roxo (Europe Store)

## Funcionalidades

- ✅ Login com JWT (access + refresh tokens)
- ✅ Listagem e filtros de produtos
- ✅ Whitelabel (temas por cliente baseado em host)
- ✅ Integração com API própria (não chama fornecedores diretamente)

## Documentação

Para mais detalhes sobre a arquitetura, consulte:

- `docs/frontend_arquitetura.md` - Documentação completa da arquitetura do frontend
