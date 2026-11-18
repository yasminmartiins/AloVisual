# AlôVisual

**Atendimento que se vê.** Aplicativo em Flutter para encontrar estabelecimentos com atendimento acessível para pessoas surdas, como hospitais, bancos, museus e serviços públicos. A própria comunidade também pode cadastrar esses locais.

Projeto Final (P2) da disciplina de desenvolvimento multiplataforma.

| Celular | Notebook |
| --- | --- |
| ![Tela inicial no celular](docs/telas/home_celular.png) | ![Tela inicial no notebook](docs/telas/home_notebook.png) |

## O problema

Muitas pessoas surdas têm a **Libras como primeira língua** e o português escrito como segunda. Textos longos e cheios de conectivos cansam e dificultam a leitura rápida. Além disso, é difícil saber antes de sair de casa se um lugar atende em Libras, se dá para falar por mensagem (sem precisar ligar) ou se a chamada é por painel visual.

O AlôVisual reúne essas informações e oferece o botão **"Ver em Libras"**: um **avatar 3D faz os sinais** da explicação do atendimento, usando o **VLibras**, tradutor oficial do Governo Federal.

## Funcionalidades

**Autenticação e perfil**
- Cadastro de usuário (nome, e-mail, senha e confirmação de senha)
- Login e logout (com confirmação)
- Sessão lembrada: ao reabrir o app, o usuário continua logado
- Telas protegidas: sem login, qualquer rota interna leva ao login, até digitando o endereço no navegador
- Tratamento de erros: campos vazios, e-mail inválido, senha curta, senhas diferentes, e-mail já cadastrado, e-mail ou senha incorretos
- **Perfil:** editar nome e e-mail, trocar a senha (pedindo a atual), sair e excluir a conta (pedindo a senha; os locais da pessoa são apagados junto)

**Tela inicial**
- Painel com o total de locais, de cidades e de locais por recurso (contado no próprio SQL)
- Cards com **selos coloridos** dos recursos de acessibilidade:
  - **Libras**: intérprete (presencial ou por vídeo) ou equipe que sinaliza
  - **WhatsApp / Texto**: atendimento por mensagem, sem precisar ligar
  - **Painel visual**: senha luminosa ou chamada na tela
- **Filtros rápidos** combináveis, filtro por **cidade**, "Meus locais" e busca por nome, endereço ou cidade

**CRUD de locais** (somente após o login)
- **Criar:** formulário em quatro etapas: foto e dados do local; contatos e horário; recursos; descrição do atendimento
- **Ler:** lista/grade na tela inicial e tela de detalhes
- **Atualizar** e **Excluir** (com confirmação): só para quem cadastrou o local. O banco também recusa alterações de outro usuário.
- **Foto** do local (as que vêm no app são do Wikimedia Commons; o usuário pode enviar a sua)

**Página do local**
- Foto grande no topo, categoria, nome e cidade
- Botões de ação: **WhatsApp** (abre a conversa com uma mensagem pronta avisando que a pessoa é surda e prefere texto), **Como chegar** (Google Maps), **Site oficial** e **E-mail**
- Endereço, horário de funcionamento, WhatsApp, telefone e e-mail, com botão de copiar
- "Copiar informações" para mandar o local para alguém

**Botão "Ver em Libras"** (três modos)
- **Português:** o texto original.
- **Ver em Libras:** abre o avatar do **VLibras** (Ícaro, Hosana ou Guga), que faz os sinais do texto no canto da tela. Clicando de novo, volta para o português. Precisa de internet e funciona na versão web.
- **Palavras-chave:** quadro de **alto contraste** com a estrutura da Glosa (palavras-chave em amarelo, letras grandes e ícones). Funciona **sem internet**, porque a conversão é feita por regras no próprio app (`GlosaService`).
- No formulário: "Testar no avatar" e prévia das palavras-chave enquanto se digita.

| Texto original | Ver em Libras |
| --- | --- |
| Para ser atendido nesta unidade, não é necessário ligar; basta enviar uma mensagem no WhatsApp da recepção e aguardar a chamada no painel. | **LOCAL:** UNIDADE ATENDIMENTO<br>**NÃO · LIGAÇÃO:** NÃO PRECISAR<br>**CHAMAR:** WHATSAPP RECEPÇÃO MENSAGEM ENVIAR<br>**ESPERAR:** PAINEL VISUAL OLHAR |

## Design

- **Celular, tablet e notebook:** o layout muda conforme a largura da tela (`lib/utils/responsive.dart`):
  - **até 599 px (celular):** lista de cards, chips de filtro e botão flutuante
  - **600 a 1023 px (tablet):** grade de 2 colunas
  - **a partir de 1024 px (notebook):** barra lateral de filtros, grade de cards, login em tela dividida, detalhes em duas colunas e prévia do "Ver em Libras" ao lado do formulário
- **Fonte Atkinson Hyperlegible**, criada pelo Braille Institute para facilitar a leitura (licença OFL, em `assets/fonts/`)
- **Ícones vetoriais** (Material Icons) e **SVG** próprios para o logo e as ilustrações (`assets/svg/`). Não há emojis.
- **Alto contraste** no quadro de Libras e cores diferentes para cada recurso e categoria

Imagens de todas as telas nos três tamanhos ficam em [`docs/telas/`](docs/telas/).

| Página do local (notebook) | Perfil (notebook) |
| --- | --- |
| ![Detalhes](docs/telas/detalhes_notebook.png) | ![Perfil](docs/telas/perfil_notebook.png) |

## Tecnologias utilizadas

| Tecnologia | Uso |
| --- | --- |
| Flutter 3 / Dart 3 | Interface e lógica (Android e Web) |
| Material 3 | Componentes visuais |
| SQLite (`sqflite`) | Base de dados local |
| `sqflite_common_ffi_web` | SQLite no navegador (WebAssembly + IndexedDB) |
| `crypto` | Hash SHA-256 das senhas |
| `shared_preferences` | Sessão do usuário logado |
| `flutter_svg` | Logo e ilustrações em SVG |
| `url_launcher` | Abrir WhatsApp, mapa, e-mail e site |
| `image_picker` | Escolher a foto do local |
| VLibras (gov.br) | Avatar 3D que traduz português para Libras (carregado em `web/index.html`) |
| `flutter_test` + `sqflite_common_ffi` | Testes automatizados |

## Como executar

Pré-requisito: [Flutter SDK](https://docs.flutter.dev/get-started/install) 3.x instalado (`flutter doctor` sem erros para a plataforma escolhida).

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

**Testes automatizados** (banco, autenticação, Glosa, formulário e o layout das telas em três tamanhos):

```bash
flutter test
```

**Gerar de novo as imagens das telas** em `docs/telas/`:

```bash
flutter test test/screens_layout_test.dart --update-goldens
```

> Dica: clone o projeto em uma pasta **sem acentos nem espaços** no caminho. No Windows, algumas ferramentas do Dart falham com caminhos como `C:\...\AlôVisual`.

## Autenticação

A autenticação é **local**, feita sobre a própria base SQLite (`lib/services/auth_service.dart`):

1. **Cadastro:** o e-mail é normalizado (minúsculas, sem espaços) e conferido na tabela `users`, onde a coluna é `UNIQUE`. A senha **não é salva**: o app gera um *salt* aleatório de 16 bytes e grava só o hash **SHA-256** de `salt + senha`, repetido 10.000 vezes.
2. **Login:** busca o usuário pelo e-mail, recalcula o hash com o *salt* dele e compara. A mensagem de erro é a mesma para e-mail inexistente e senha errada, para não revelar quais e-mails existem.
3. **Sessão:** o id do usuário logado fica no `SharedPreferences`. Ao abrir o app, `restoreSession()` recupera o usuário.
4. **Logout:** apaga a sessão e volta para o login, limpando a pilha de telas.
5. **Proteção de telas:** toda rota passa por `AppRoutes.onGenerateRoute` (`lib/routes/app_routes.dart`), que manda para o login quem tenta abrir uma tela interna sem estar autenticado.

## Base de dados

SQLite, arquivo `alovisual.db`. No Android, ele fica na pasta de bancos do app. No navegador, o SQLite roda em WebAssembly (`web/sqlite3.wasm`) e os dados ficam no IndexedDB.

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
| name, address, city | TEXT | |
| website | TEXT | opcional |
| category | TEXT | nome do enum `PlaceCategory` |
| whatsapp, phone, email, opening_hours | TEXT | contatos e horário (opcionais) |
| image_asset | TEXT | foto que vem com o app (caminho em `assets/images/places/`) |
| photo | BLOB | foto enviada pelo usuário (bytes da imagem) |
| photo_credit | TEXT | autor e licença da foto |
| has_libras, has_text_service, has_visual_panel | INTEGER | 0 ou 1 (SQLite não tem booleano) |
| description | TEXT | texto convertido pelo "Ver em Libras" |
| created_at, updated_at | TEXT | datas ISO 8601 |

`UPDATE` e `DELETE` usam `WHERE id = ? AND user_id = ?`, então só o dono do registro consegue alterá-lo.

## Fontes dos dados

O banco já vem com **8 locais reais** (`lib/data/real_places.dart`), pesquisados em novembro de 2026. Um recurso só foi marcado quando alguma fonte o confirma. Por isso **nenhum local tem "painel visual"**: não encontramos fonte que confirme painel ou senha luminosa nesses lugares. Informações de atendimento mudam, e o app sugere conferir no site oficial antes de ir.

| Local | Cidade | Fontes |
| --- | --- | --- |
| INES – Instituto Nacional de Educação de Surdos | Rio de Janeiro - RJ | [visita setorial](https://www.gov.br/pt-br/servicos/realizar-visita-setorial-ao-instituto-nacional-de-educacao-de-surdos), [acervo histórico](https://www.gov.br/pt-br/servicos/realizar-consulta-no-acervo-historico-do-ines) |
| Pinacoteca de São Paulo – Pina Luz | São Paulo - SP | [acessibilidade](https://pinacoteca.org.br/en/visita/acessibilidade/), [visita em Libras](https://pinacoteca.org.br/en/programacao/atividades/visita-especial/visita-educativa-em-libras/) |
| Museu do Amanhã | Rio de Janeiro - RJ | [acessibilidade](https://museudoamanha.org.br/visite/acessibilidade) |
| Central de Libras – Prefeitura de Curitiba | Curitiba - PR | [cartilha da Prefeitura (PDF)](https://mid.curitiba.pr.gov.br/2024/00459572.pdf), [notícia](https://www.curitiba.pr.gov.br/noticias/central-de-libras-comemora-10-anos-na-vida-da-comunidade-surda-de-curitiba/72818) |
| Poupatempo Sé | São Paulo - SP | [site oficial](https://www.poupatempo.sp.gov.br/), [Libras no app](https://abcdoabc.com.br/cidadaos-surdos-de-todo-o-estado-ja-podem-solicitar-atendimento-em-libras-no-app-do-poupatempo/) |
| InCor – Instituto do Coração (HC-FMUSP) | São Paulo - SP | [site oficial](https://www2.incor.usp.br/sites/incor2024/), [convênio São Libras](https://www.abcdoabc.com.br/sedpcd-e-hc-firmam-convenio-para-o-programa-sao-libras/) |
| CAIXA – Agência Sé | São Paulo - SP | [Libras na CAIXA](https://www.caixa.gov.br/atendimento/libras/Paginas/default.aspx), [WhatsApp CAIXA](https://www.caixa.gov.br/atendimento/canais-digitais/whatsapp/Paginas/default.aspx), [notícia](https://abcdoabc.com.br/caixa-atendimento-libras-canais-fisicos/) |
| il Sordo Gelateria – Treze de Julho | Aracaju - SE | [site oficial](https://ilsordo.com), [Agência Sebrae](https://agenciasebrae.com.br/cultura-empreendedora/inclusao-para-todos-empreendedor-surdo-cria-franquia-de-gelatos-e-fatura-r-16-milhao-por-ano) |

**Fotos** (Wikimedia Commons, licenças livres; o crédito aparece na página de cada local):

| Local | Autor | Licença |
| --- | --- | --- |
| Museu do Amanhã | Mariordo (Mario Roberto Durán Ortiz) | [CC BY-SA 4.0](https://commons.wikimedia.org/wiki/File:Museu_do_Amanha_05_2016_Rio_2085.jpg) |
| Poupatempo Sé (interior, 2005) | Wagner Tamanaha | [CC BY-SA 2.0](https://commons.wikimedia.org/wiki/File:Lustres_no_Poupatempo_(2250195061).jpg) |
| InCor | Maxpana3 | [CC BY-SA 4.0](https://commons.wikimedia.org/wiki/File:Instituto_corazon_Hospital_Clinicas_SaoPaulo.jpg) |

Os outros locais aparecem com a arte da categoria. Contatos e horários vêm das páginas oficiais; o WhatsApp do Poupatempo e o 0800 da CAIXA são canais gerais, não da unidade.

## Estrutura do projeto

```
lib/
├── main.dart                      # inicia o banco (web), restaura a sessão e abre o app
├── routes/app_routes.dart         # rotas nomeadas + proteção das telas
├── data/real_places.dart          # os 8 locais reais que vêm no banco
├── models/                        # AppUser, Place, PlaceCategory, AccessibilityFeature,
│                                  # PlaceStats, GlosaLine
├── services/
│   ├── auth_service.dart          # cadastro, login, logout, sessão, hash
│   ├── database_service.dart      # tabelas, CRUD, filtros e totais (SQLite)
│   ├── glosa_service.dart         # palavras-chave (português → Glosa)
│   └── libras_avatar_service.dart # avatar VLibras (web) com versão "stub" fora da web
├── screens/                       # login, cadastro, início, formulário, detalhes, perfil
├── widgets/                       # logo, card, selos, quadro de Libras, layout do login...
├── theme/app_theme.dart           # cores, fonte e estilos
└── utils/                         # validações, links (WhatsApp, mapa), datas, tamanhos de tela
assets/
├── fonts/                         # Atkinson Hyperlegible (OFL)
├── images/places/                 # fotos dos locais (Wikimedia Commons)
└── svg/                           # logo, ondas e ilustração de lista vazia
test/                              # testes do banco, autenticação, Glosa, formulário e layout
docs/                              # guia de estudo e imagens das telas
```

## Como funciona o avatar (VLibras)

O [VLibras](https://www.gov.br/governodigital/pt-br/vlibras) é a suíte oficial e gratuita do Governo Federal que traduz português para Libras com um avatar 3D. O script dele é carregado em `web/index.html`, junto com uma pequena "ponte" em JavaScript (`window.aloVisualLibras`). No Dart, `LibrasAvatarService` chama essa ponte por `dart:js_interop`. A escolha entre a versão web e a versão sem avatar é feita por *import condicional*, então o mesmo código compila no Android.

## Como funciona a conversão para Glosa (palavras-chave)

`lib/services/glosa_service.dart` aplica regras simples, trecho por trecho:

1. Divide o texto em trechos (pontuação, vírgula, " e ", " mas ").
2. Remove artigos, preposições, pronomes e conectivos ("o", "de", "para", "ele", "basta"...).
3. Coloca os verbos no infinitivo e troca palavras por formas mais diretas ("aguarde" → ESPERAR, "necessário" → PRECISAR).
4. Reordena: **lugar/canal → objeto → NÃO → ação**, deixando o verbo no fim.
5. Dá a cada linha um tema com ícone (LOCAL, CHAMAR, LIGAÇÃO, ESPERAR, HORÁRIO, DOCUMENTO...). Se houver negação, a linha aparece em vermelho, com um ícone de proibido.

É uma **aproximação didática** da estrutura da Libras e não substitui um intérprete.

## Autora

Yasmin Arcanjo Martins
