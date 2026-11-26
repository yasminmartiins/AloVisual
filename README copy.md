# AlôVisual

**Atendimento que se vê.** Aplicativo em Flutter para encontrar locais (hospitais, bancos, museus, serviços públicos) com atendimento acessível para pessoas surdas, e para a comunidade cadastrar esses locais.

Projeto Final (P2) de desenvolvimento multiplataforma.

| Celular | Notebook |
| --- | --- |
| ![Tela inicial no celular](docs/telas/home_celular.png) | ![Tela inicial no notebook](docs/telas/home_notebook.png) |

## O problema

Muitas pessoas surdas têm a Libras como primeira língua e o português escrito como segunda. Antes de sair de casa, é difícil saber se um lugar atende em Libras, se dá para falar por mensagem (sem ligar) ou se a chamada é por painel. O AlôVisual reúne essas informações e tem o botão **"Ver em Libras"**: um avatar 3D (VLibras, do Governo Federal) faz os sinais do texto de atendimento.

## Funcionalidades

- **Autenticação:** cadastro, login, logout, sessão lembrada e telas protegidas (sem login, tudo leva para o login). Mostra erros de campo vazio, e-mail inválido, senha curta, senhas diferentes, e-mail já cadastrado e login inválido.
- **Perfil:** editar nome e e-mail, trocar a senha, sair e excluir a conta.
- **CRUD de locais:** criar, ver, editar e excluir (com confirmação). Só quem cadastrou pode editar e excluir.
- **Tela inicial:** busca, filtros por recurso, por cidade e "Meus locais", e a quantidade de locais por recurso.
- **Página do local:** foto, botões de **WhatsApp** (com mensagem pronta), **Como chegar** (Google Maps), site e e-mail, além de horário, contatos e recursos.
- **Ver em Libras**, com três modos:
  - Português: o texto original.
  - Ver em Libras: avatar do VLibras (precisa de internet e funciona no navegador).
  - Palavras-chave: quadro em alto contraste gerado pelo próprio app, sem internet.
- **Celular e notebook:** as telas se adaptam à largura (`context.isWide`, em `lib/theme/app_theme.dart`).

## Tecnologias

| Tecnologia | Para quê |
| --- | --- |
| Flutter 3 / Dart 3 | o app (web e Android) |
| SQLite (`sqflite`, `sqflite_common_ffi_web`) | base de dados (no navegador, via WebAssembly) |
| `crypto` | hash SHA-256 das senhas |
| `shared_preferences` | lembrar quem está logado |
| `flutter_svg`, `image_picker`, `url_launcher` | logo em SVG, escolher foto, abrir WhatsApp/mapa/site |
| VLibras (gov.br) | avatar de Libras (carregado em `web/index.html`) | 
| VLibras (gov.br) | Avatar de Libras (carregado em `web/index.html`) | 
| VLibras (gov.br) | Avatar de Libras (carregado em `web/index.html`) |


## Como executar

Pré-requisito: [Flutter SDK](https://docs.flutter.dev/get-started/install) instalado.

```bash
flutter pub get
flutter run -d chrome
```

No Android (emulador aberto): `flutter run`. Testes: `flutter test`.

> Clone o projeto numa pasta **sem acentos** no caminho: no Windows, algumas ferramentas do Dart falham com caminhos como `C:\...\AlôVisual`.

## Autenticação

Fica em `lib/services/auth_service.dart`, usando a própria base SQLite:

- **Cadastro:** confere se o e-mail já existe e grava o usuário. A senha **não é salva**: o app guarda só o hash SHA-256 de `salt + senha`, em que o *salt* é um texto aleatório diferente para cada usuário.
- **Login:** recalcula o hash com o salt do usuário e compara com o que está no banco.
- **Sessão:** o id de quem está logado fica no `SharedPreferences`.
- **Proteção de telas:** `lib/routes.dart` manda para o login quem não está logado.

## Base de dados

SQLite, em `lib/services/database_service.dart`. Tem duas tabelas:2

- **`users`:** `id`, `name`, `email` (único), `password_hash` e `salt`.
- **`places`:** `id`, `user_id` (chave estrangeira com `ON DELETE CASCADE`), `name`, `category`, `address`, `city`, contatos e horário (opcionais), foto (`image_asset` ou `photo` BLOB, mais `photo_credit`), os recursos `has_libras`, `has_text_service` e `has_visual_panel` (0 ou 1), `description` e `created_at`.

`UPDATE` e `DELETE` usam `WHERE id = ? AND user_id = ?`, então só o dono altera o local.

| Página do local (notebook) | Perfil (celular) |
| --- | --- |
| ![Detalhes](docs/telas/detalhes_notebook.png) | ![Perfil](docs/telas/perfil_celular.png) |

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
├── main.dart              # abre o banco, restaura a sessão e inicia o app
├── routes.dart            # lista de telas + proteção por login
├── data/real_places.dart  # os 8 locais reais que já vêm no banco
├── models/                # AppUser, Place, PlaceCategory, AccessibilityFeature, GlosaLine
├── services/
│   ├── auth_service.dart        # cadastro, login, logout, perfil
│   ├── database_service.dart    # tabelas e CRUD (SQLite)
│   ├── glosa_service.dart       # palavras-chave (português -> Glosa)
│   └── libras_avatar_*.dart     # avatar VLibras (web) / sem avatar (Android)
├── widgets/               # peças reaproveitadas (logo, card, campos, Ver em Libras)
├── theme/app_theme.dart   # cores, fonte e celular x notebook
└── utils/                 # validações e links (WhatsApp, mapa)
assets/                    # fonte, SVGs e fotos dos locais
test/                      # testes do banco, login, Glosa e telas
test2/                     # testes de banco, login, Glsoa e telas 2  
docs/GUIA_DE_ESTUDO.md     # onde mexer para cada tipo de alteração
```

## Autora

Yasmin Arcanjo Martins

