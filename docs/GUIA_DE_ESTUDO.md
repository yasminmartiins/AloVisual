# Guia de estudo: como alterar o AlôVisual

Roteiro para a alteração em sala. Para cada pedido comum, os arquivos que mudam e em que ordem.

## O caminho de um dado

```
Tela (screens/)  →  Serviço (services/)  →  SQLite
   ↑                                           │
   └──────────── Modelo (models/) ←────────────┘
```

- A **tela** nunca escreve SQL. Ela chama `DatabaseService.instance.<método>()` ou `AuthService.instance.<método>()`.
- O **serviço** fala com o banco e devolve **modelos** (`Place`, `AppUser`).
- O **modelo** sabe se converter de/para `Map` (`toMap` / `fromMap`), que é o formato que o SQLite usa.

## Onde está cada parte do CRUD

| Operação | Tela | Método do banco |
| --- | --- | --- |
| Create | `place_form_screen.dart` → `_save()` | `insertPlace` |
| Read (lista) | `home_screen.dart` → `_loadPlaces()` | `getPlaces` |
| Read (um) | `place_detail_screen.dart` → `initState` | `getPlaceById` |
| Update | `place_form_screen.dart` → `_save()` (quando `_isEditing`) | `updatePlace` |
| Delete | `place_detail_screen.dart` → `_delete()` | `deletePlace` |

## Pedido: "acrescente um campo novo ao local" (ex.: telefone)

1. **Modelo** `lib/models/place.dart`: crie `final String? phone;`, coloque no construtor, no `copyWith`, no `toMap` (`'phone': phone`) e no `fromMap` (`phone: map['phone'] as String?`).
2. **Banco** `lib/services/database_service.dart`:
   - acrescente `phone TEXT` no `CREATE TABLE places`;
   - mude `_version` de `1` para `2`;
   - no `onUpgrade`, descomente o exemplo (`ALTER TABLE places ADD COLUMN phone TEXT`).
   Sem isso, quem já tinha o banco criado não ganha a coluna nova.
3. **Formulário** `lib/screens/place_form_screen.dart`: crie `_phoneController` (inicie no `initState` e faça `dispose`), acrescente um `TextFormField` e passe `phone: _phoneController.text.trim()` ao montar o `Place` no `_save()`.
4. **Detalhes** `lib/screens/place_detail_screen.dart`: mostre o telefone no cabeçalho `_Header` (junto do endereço) ou crie mais uma `_Section` em `_Body`, com o ícone `Icons.phone`.
5. Rode `flutter test` e teste no app.

> Atalho no navegador: em vez do `onUpgrade`, dá para apagar os dados do site (F12 → Application → Storage → Clear site data) para o banco ser recriado do zero.

## Pedido: "acrescente uma categoria" (ex.: Farmácia)

Só `lib/models/place_category.dart`: acrescente `farmacia('Farmácia', Icons.local_pharmacy_outlined, Color(0xFF2B8A3E)),` (nome, ícone e cor). O formulário e os cards usam a lista do enum automaticamente.

## Pedido: "acrescente um recurso de acessibilidade" (ex.: Atendimento prioritário)

1. `lib/models/accessibility_feature.dart`: novo item do enum (ícone, nomes, dica, coluna, cor).
2. `lib/models/place.dart`: novo `bool`, mais um caso no `features`, no `has()`, no `toMap` e no `fromMap`.
3. `lib/services/database_service.dart`: nova coluna `INTEGER NOT NULL DEFAULT 0` (e `_version`/`onUpgrade`, como no telefone).
4. `lib/screens/place_form_screen.dart`: no `_save()`, preencha o novo `bool` com `_features.contains(...)`.

Filtro, selo e caixa de seleção aparecem sozinhos, porque as telas percorrem `AccessibilityFeature.values`.

## Pedido: "acrescente ou corrija um local que já vem no app"

Os locais iniciais estão em `lib/data/real_places.dart`. Eles só são gravados quando o banco é criado, então, depois de mudar o arquivo, apague os dados do site no navegador (F12 → Application → Storage → Clear site data) para o banco ser recriado.

## Pedido: "mude a aparência"

- Cores e fonte: `lib/theme/app_theme.dart` (classe `AppColors`).
- Tamanhos de tela: `lib/utils/responsive.dart` (`compact` até 599 px, `medium` até 1023 px, `expanded` acima).
- Cada tela tem uma versão estreita e uma larga. Ex.: `HomeScreen` tem `_buildNarrow` (celular) e `_buildWide` (notebook).

## Pedido: "mude uma validação"

Tudo em `lib/utils/validators.dart`. Ex.: senha com 8 caracteres → troque o `6` em `password()`. Para validar um campo novo, crie uma função que devolve a mensagem de erro (ou `null` se estiver certo) e use no `validator:` do campo.

## Pedido: "crie uma tela nova"

1. Crie `lib/screens/minha_tela.dart` (um `StatelessWidget` ou `StatefulWidget` com `Scaffold`).
2. Em `lib/routes/app_routes.dart`: crie a constante do nome (`static const minhaTela = '/minha-tela';`), coloque em `_known`, em `_protected` se exigir login, e um caso no `switch`.
3. Para abrir: `Navigator.of(context).pushNamed(AppRoutes.minhaTela);`

## Pedido: "mude a ordenação / acrescente um filtro"

`getPlaces()` em `database_service.dart` monta o `WHERE` e o `ORDER BY`. Ex.: mais recentes primeiro → `ORDER BY p.created_at DESC`. Um filtro novo vira um parâmetro do método e mais um item na lista `where`.

## Pedido: "o Ver em Libras não entendeu uma palavra"

Em `lib/services/glosa_service.dart`:
- palavra que deve sumir → `_stopwords`;
- verbo conjugado → `_lexicon` com `_Kind.verb` (ex.: `'confirme': _Entry('CONFIRMAR', _Kind.verb)`);
- lugar/canal → `_lexicon` com `_Kind.context`;
- tema novo com ícone → mais um `_Topic` na lista `_topics` (a ordem é a prioridade).

Escreva um teste em `test/glosa_service_test.dart` com a frase e o resultado esperado.

## Comandos úteis

```bash
flutter pub get        # baixa as dependências
flutter run -d chrome  # roda no navegador
flutter test           # roda os testes
flutter analyze        # procura erros e avisos no código
```

## Onde ficam as partes novas

- **Avatar de Libras (VLibras):** `web/index.html` carrega o VLibras e cria `window.aloVisualLibras`. O Dart chama essa ponte em `lib/services/libras_avatar_web.dart`. Fora da web, `libras_avatar_stub.dart` responde "não disponível" e a tela oferece as palavras-chave.
- **Os três modos do "Ver em Libras":** `lib/widgets/libras_description.dart` (`_Mode.portugues`, `_Mode.libras`, `_Mode.palavras`).
- **Botões de WhatsApp, mapa e e-mail:** `lib/utils/links.dart` monta os links (`wa.me`, Google Maps, `mailto:`); a página do local usa em `_QuickActions`.
- **Foto do local:** `image_picker` no formulário (`_pickPhoto`) guarda os bytes na coluna `photo` (BLOB). `lib/widgets/place_image.dart` mostra a foto ou a arte da categoria.
- **Perfil:** `lib/screens/profile_screen.dart` usa `AuthService.updateProfile`, `changePassword` e `deleteAccount`.

## Pedido: "acrescente um campo ao perfil" (ex.: telefone do usuário)

1. Coluna nova em `users` (`database_service.dart`, no `CREATE TABLE` e no `onUpgrade`).
2. Campo em `AppUser` (`toMap`/`fromMap`).
3. Parâmetro em `updateUserProfile` e em `AuthService.updateProfile`.
4. Mais um `TextFormField` em `_PersonalForm` (`profile_screen.dart`).
