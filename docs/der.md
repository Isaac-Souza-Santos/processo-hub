## DER - Whitelabel Commerce API

```
+--------------+        +-----------------+        +------------------+
|   clients    |        |      users      |        |   refresh_tokens |
+--------------+        +-----------------+        +------------------+
| id (PK)      | 1    * | id (PK)         | 1    * | id (PK)          |
| name         |------< | name            |------< | user_id (FK)     |
| domain (UQ)  |        | email (UQ)      |        | token (UQ)       |
| theme        |        | password_hash   |        | created_at       |
| allowed_suppliers(*)  | roles(*)        |        +------------------+
| created_at   |        | client_ids(*)   |
| updated_at   |        | created_at      |
+--------------+        | updated_at      |
                        +-----------------+
```

- `clients.allowed_suppliers`: lista (JSON) com os fornecedores habilitados para cada whitelabel.
- `users.roles`: lista (JSON) com os papéis (`admin`, `manager`).
- `users.client_ids`: lista (JSON) indicando em quais lojas o usuário atua.
- `refresh_tokens.token`: token de refresh armazenado com hash (bcrypt) para validação e rotação segura.

> Observação: as entidades de produtos permanecem externalizadas, pois o catálogo agrega dados diretamente dos fornecedores. Se optar por persistir produtos, recomenda-se criar tabelas `suppliers`, `products`, `product_prices` e relacioná-las com `clients` para visibilidade segmentada.
