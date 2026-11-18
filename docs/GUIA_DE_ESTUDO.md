# Guia de estudo: onde mexer no AlôVisual

## Como os dados andam

```
Tela (screens/)  ->  Serviço (services/)  ->  SQLite
      ^                                         |
      +-------------- Modelo (models/) <--------+
```

- A **tela** nunca escreve SQL: chama `DatabaseService.instance.algumaCoisa()` ou `AuthService.instance.algumaCoisa()`.
- O **modelo** (`Place`, `AppUser`) converte objeto ↔ linha do banco com `toMap()` e `fromMap()`.

## Onde está cada parte do CRUD

| Operação | Tela (arquivo → método) | Banco (`database_service.dart`) |
| --- | --- | --- |
| Criar | `place_form_screen.dart` → `_salvar` | `insertPlace` |
| Listar | `home_screen.dart` → `_carregar` | `getPlaces` |
| Ver um | `place_detail_screen.dart` → `_carregar` | `getPlace` |
| Editar | `place_form_screen.dart` → `_salvar` | `updatePlace` |
| Excluir | `place_detail_screen.dart` → `_excluir` | `deletePlace` |

## Alterações comuns, passo a passo

### Acrescentar um campo ao local (ex.: "estacionamento")
1. `lib/models/place.dart`: crie o atributo (`final String? estacionamento;`), coloque no construtor, no `toMap` (`'estacionamento': estacionamento`) e no `fromMap` (`estacionamento: map['estacionamento'] as String?`).
2. `lib/services/database_service.dart`: acrescente `estacionamento TEXT,` no `CREATE TABLE places`.
3. `lib/screens/place_form_screen.dart`: crie o controller (copie a linha do `_horario`), acrescente um `_campo(...)` e passe `estacionamento: _opcional(_estacionamento)` no `_montarLocal`.
4. `lib/screens/place_detail_screen.dart`: mostre em `_informacoes` com `_info(Icons.local_parking, 'Estacionamento', ...)`.
5. No navegador, apague os dados do site (F12 → Application → Storage → **Clear site data**) para o banco ser recriado com a coluna nova.

### Nova categoria (ex.: Farmácia)
Só `lib/models/place_category.dart`: `farmacia('Farmácia', Icons.local_pharmacy_outlined, Color(0xFF2B8A3E)),`

### Novo recurso de acessibilidade
1. `lib/models/accessibility_feature.dart`: nova linha no enum.
2. `lib/models/place.dart`: novo `bool`, mais um caso no `has()`, no `toMap` e no `fromMap`.
3. `lib/services/database_service.dart`: nova coluna `INTEGER NOT NULL` e mais um `SUM(...)` em `getStats`.
4. `lib/screens/place_form_screen.dart`: preencha o `bool` no `_montarLocal`.

Filtro, selo e caixa de seleção aparecem sozinhos, porque as telas percorrem `AccessibilityFeature.values`.

### Mudar uma validação
`lib/utils/validators.dart`. Ex.: senha com 8 caracteres → troque o `6` em `password`.

### Nova tela
1. Crie `lib/screens/minha_tela.dart` (copie a estrutura de outra tela).
2. `lib/routes.dart`: crie `static const minhaTela = '/minha-tela';` e acrescente no `switch`.
3. Para abrir: `Navigator.pushNamed(context, Routes.minhaTela);`

### Ordem da lista / novo filtro
`getPlaces` em `database_service.dart`: `ORDER BY p.name` define a ordem (ex.: `ORDER BY p.created_at DESC` para os mais novos primeiro). Um filtro novo vira mais um parâmetro e mais um `where.add(...)`.

### Cores, fonte e aparência
`lib/theme/app_theme.dart` (`AppColors`). Para trocar o layout entre celular e notebook, use `context.isWide`.

### Palavras-chave não entenderam uma palavra
`lib/services/glosa_service.dart`, nas listas do fim do arquivo. Ex.: em `_acoes`, `'CONFIRMAR': 'confirmar confirme'`.

### Perfil: novo dado do usuário
1. Coluna em `users` (`database_service.dart`).
2. Campo em `AppUser` (`toMap`/`fromMap`).
3. `AuthService.updateProfile` e o formulário em `profile_screen.dart`.

## Comandos

```bash
flutter pub get        # baixa as dependências
flutter run -d chrome  # roda no navegador
flutter test           # roda os testes
flutter analyze        # procura erros no código
```
