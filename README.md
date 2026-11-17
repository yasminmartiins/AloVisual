# AlôVisual 🤟

Aplicativo em **Flutter** para encontrar estabelecimentos (hospitais, bancos, lojas, repartições públicas) que oferecem **atendimento acessível para pessoas surdas**, e para a própria comunidade cadastrar esses locais.

Projeto Final (P2) da disciplina de desenvolvimento multiplataforma.

## O problema

Muitas pessoas surdas têm a **Libras como primeira língua** e o português escrito como segunda. Textos longos e cheios de conectivos cansam e dificultam a leitura rápida. Além disso, não é fácil saber de antemão se um lugar tem intérprete, se atende por mensagem (sem precisar ligar) ou se chama pelo painel visual.

O AlôVisual junta essas informações em um só lugar e oferece o botão **"Ver em Libras"**, que reescreve a explicação do atendimento na estrutura visual da **Glosa** (forma escrita que representa a sintaxe da Libras).

## Funcionalidades

**Autenticação**
- Cadastro de usuário (nome, e-mail, senha e confirmação de senha)
- Login e logout (com confirmação)
- Sessão lembrada: ao reabrir o app, o usuário continua logado
- Telas protegidas: sem login, qualquer rota interna redireciona para o login (inclusive digitando o endereço no navegador)
- Tratamento de erros: campos vazios, e-mail inválido, senha curta, senhas diferentes, e-mail já cadastrado, e-mail ou senha incorretos

**Tela inicial (Home)**
- Lista de locais com **selos coloridos** no card:
  - 🤟 Intérprete de Libras
  - 💬 Atendimento por WhatsApp / Texto (sem precisar ligar)
  - 👀 Painel visual / Senha luminosa
- **Filtros rápidos** no topo (podem ser combinados) e filtro **"Meus locais"**
- Busca por nome ou endereço

**CRUD de locais** (somente após o login)
- **Criar:** botão "+ Novo local" abre o formulário com nome, categoria, endereço, recursos de acessibilidade e descrição do atendimento
- **Ler:** lista na Home e tela de detalhes
- **Atualizar:** quem cadastrou o local pode editá-lo
- **Excluir:** quem cadastrou pode excluir, com confirmação
- Cada local fica vinculado ao usuário que o cadastrou: só o dono vê os botões de editar e excluir, e o banco também recusa a alteração vinda de outro usuário

**Botão "Ver em Libras"**
- Nos detalhes do local, troca o texto em português por um quadro de **alto contraste** (fundo preto, letras grandes, ícones e palavras-chave em caixa alta). Clicando de novo, volta para o português.
- Funciona **sem internet e sem vídeos**: a conversão é feita por regras no próprio app.
- No formulário há uma **prévia** para quem está cadastrando ver como o texto vai ficar.

Exemplo:

> Para ser atendido nesta unidade, não é necessário ligar; basta enviar uma mensagem no WhatsApp da recepção e aguardar a chamada no painel.

vira

```
📍 LOCAL: UNIDADE ATENDIMENTO
❌ LIGAÇÃO: NÃO PRECISAR
💬 CHAMAR: WHATSAPP RECEPÇÃO MENSAGEM ENVIAR
👀 ESPERAR: PAINEL VISUAL OLHAR
```

## Tecnologias utilizadas

| Tecnologia | Uso |
| --- | --- |
| Flutter 3 / Dart 3 | Interface e lógica (Android e Web) |
| Material 3 | Componentes visuais |
| SQLite (`sqflite`) | Base de dados local |
| `sqflite_common_ffi_web` | SQLite no navegador (WebAssembly + IndexedDB) |
| `crypto` | Hash SHA-256 das senhas |
| `shared_preferences` | Guardar a sessão do usuário logado |
| `flutter_test` + `sqflite_common_ffi` | Testes automatizados |

## Como executar

Pré-requisitos: [Flutter SDK](https://docs.flutter.dev/get-started/install) 3.x instalado (`flutter doctor` sem erros para a plataforma escolhida).

```bash
git clone <url-do-repositorio> alovisual
cd alovisual
flutter pub get
```

**No navegador (Chrome):**

```bash
flutter run -d chrome
```

**No Android (emulador aberto ou celular conectado):**

```bash
flutter run
```

**Testes automatizados:**

```bash
flutter test
```

> Dica: clone o projeto em uma pasta **sem acentos ou espaços** no caminho. Algumas ferramentas do Dart no Windows falham com caminhos como `C:\...\AlôVisual`.

Na primeira execução o banco já vem com **3 locais de exemplo** (cadastrados pela "Equipe AlôVisual"). Para testar, crie uma conta na tela de cadastro.

## Autenticação

A autenticação é **local**, feita sobre a própria base SQLite (`lib/services/auth_service.dart`):

1. **Cadastro:** o e-mail é normalizado (minúsculas, sem espaços) e verificado na tabela `users` (a coluna é `UNIQUE`). A senha **não é salva**: o app gera um *salt* aleatório de 16 bytes e grava apenas o hash **SHA-256** de `salt + senha`, repetido 10.000 vezes.
2. **Login:** busca o usuário pelo e-mail, recalcula o hash com o *salt* dele e compara. A mensagem de erro é a mesma para e-mail inexistente e senha errada, para não revelar quais e-mails existem.
3. **Sessão:** o id do usuário logado fica no `SharedPreferences`; ao abrir o app, `restoreSession()` recupera o usuário.
4. **Logout:** apaga a sessão e volta para o login, limpando a pilha de telas.
5. **Proteção de telas:** todas as rotas passam por `AppRoutes.onGenerateRoute` (`lib/routes/app_routes.dart`), que manda para o login quem tenta abrir uma tela interna sem estar autenticado.

## Base de dados

SQLite, arquivo `alo_visual.db`. No Android fica na pasta de bancos do app; no navegador, o SQLite roda em WebAssembly (`web/sqlite3.wasm`) e os dados ficam no IndexedDB.

Todo o SQL fica em `lib/services/database_service.dart`.

**Tabela `users`**

| Coluna | Tipo | Observação |
| --- | --- | --- |
| id | INTEGER | chave primária |
| name | TEXT | |
| email | TEXT | único |
| password_hash | TEXT | SHA-256 em hexadecimal |
| salt | TEXT | aleatório, por usuário |
| created_at | TEXT | data ISO 8601 |

**Tabela `places`**

| Coluna | Tipo | Observação |
| --- | --- | --- |
| id | INTEGER | chave primária |
| user_id | INTEGER | chave estrangeira para `users(id)`, `ON DELETE CASCADE` |
| name, address | TEXT | |
| category | TEXT | nome do enum `PlaceCategory` |
| has_libras, has_text_service, has_visual_panel | INTEGER | 0 ou 1 (SQLite não tem booleano) |
| description | TEXT | texto convertido pelo "Ver em Libras" |
| created_at, updated_at | TEXT | datas ISO 8601 |

`UPDATE` e `DELETE` usam `WHERE id = ? AND user_id = ?`, então só o dono do registro consegue alterá-lo.

## Estrutura do projeto

```
lib/
├── main.dart                     # inicia o banco (web), restaura a sessão e abre o app
├── routes/app_routes.dart        # rotas nomeadas + proteção das telas
├── models/
│   ├── app_user.dart             # usuário
│   ├── place.dart                # local (com toMap/fromMap)
│   ├── place_category.dart       # categorias (enum)
│   ├── accessibility_feature.dart# recursos: Libras, Texto, Painel (enum)
│   └── glosa_line.dart           # uma linha do quadro "Ver em Libras"
├── services/
│   ├── auth_service.dart         # cadastro, login, logout, sessão, hash
│   ├── database_service.dart     # tabelas e CRUD (SQLite)
│   └── glosa_service.dart        # conversão português → Glosa
├── screens/
│   ├── login_screen.dart
│   ├── register_screen.dart
│   ├── home_screen.dart          # lista, busca e filtros
│   ├── place_form_screen.dart    # criar / editar local
│   └── place_detail_screen.dart  # detalhes, Ver em Libras, editar, excluir
├── widgets/                      # componentes reutilizáveis (card, selo, quadro de Glosa...)
├── theme/app_theme.dart          # cores e estilos
└── utils/                        # validações e formatação de data
test/                             # testes do banco, da autenticação, da Glosa e do formulário
```

## Como funciona a conversão para Glosa

`lib/services/glosa_service.dart` aplica regras simples, frase por frase:

1. Divide o texto em trechos (pontuação, vírgula, " e ", " mas ").
2. Remove artigos, preposições e conectivos ("o", "de", "para", "basta"...).
3. Coloca verbos no infinitivo e troca palavras por formas mais diretas ("aguarde" → ESPERAR, "necessário" → PRECISAR).
4. Reordena: **lugar/canal → objeto → NÃO → ação**, deixando o verbo no fim.
5. Dá um tema com ícone a cada linha (📍 LOCAL, 💬 CHAMAR, 📞 LIGAÇÃO, 👀 ESPERAR, 🕐 HORÁRIO, 📄 DOCUMENTO...). Se houver negação, o ícone vira ❌.

É uma **aproximação didática** da estrutura da Libras, não substitui um intérprete.

## Autora

Yasmin Arcanjo Martins
