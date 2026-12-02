# Persistência Local de Sessão e Dados do Usuário

## 1. Objetivo

Este documento descreve como o **Verbum - Bíblia Sagrada** mantém
localmente a sessão e os dados mínimos do usuário entre execuções do
aplicativo, sem depender de autenticação em servidor.

O comportamento esperado é:

- Após um login local bem-sucedido, o app mantém o nome informado no
  dispositivo.
- A foto escolhida na Biblioteca é copiada para o armazenamento privado do
  app e reaparece na Biblioteca e na barra superior após reiniciar.
- Ao fechar e abrir o app novamente, a pessoa continua na sessão e segue
  para a Home sem precisar preencher o login outra vez.
- Ao selecionar **Sair do app** na Biblioteca, o app remove os dados da
  sessão local e retorna para o login.
- A senha nunca é salva.

O login continua mockado. A persistência local restaura a experiência no
dispositivo, mas não autentica uma identidade em um servidor.

## 2. Estado Atual

O login é mockado:

- `LoginPage` valida nome completo e senha.
- `MockAuthenticationRepository` aguarda brevemente e considera o login
  concluído, sem validar credenciais contra um servidor.
- Após o sucesso do login mockado, `LocalAuthenticationRepository`
  persiste o nome completo; a foto de perfil é salva posteriormente na
  Biblioteca, quando selecionada.
- A splash solicita ao `AppRouter` a restauração da sessão; uma sessão
  válida abre a Home, e a ausência ou invalidade abre o login.
- O botão de saída da Biblioteca pede confirmação e encerra a sessão
  local antes de retornar ao login.
- O logout remove o nome e a foto da sessão, além dos registros de hinos e
  versículos salvos.
- O card “Sua jornada” na Home usa valores demonstrativos fixos; o
  progresso de leitura ainda não é salvo nem restaurado.

Portanto, a funcionalidade é uma **restauração de sessão local para
conveniência**, não uma autenticação real nem uma barreira de segurança.

## 3. Escopo e Decisões

### 3.1. Dados da sessão

Na implementação atual, a sessão persiste o nome completo necessário para
personalizar a Home e, quando selecionada, a foto de perfil. A senha nunca
é persistida.

| Dado | Persistir? | Remover ao sair? | Motivo |
|---|---:|---:|---|
| Nome completo | Sim | Sim | Restaurar a saudação e identificar a sessão local |
| Senha | Não | Não se aplica | Não é necessária para restaurar a sessão e não deve ser armazenada |
| Estado de sessão | Derivado do nome válido salvo | Sim | Evita manter um indicador duplicado que possa divergir do perfil |
| Foto de perfil | Caminho local, se selecionada | Sim | Identifica visualmente a pessoa na Biblioteca e na barra superior |
| Cache de conteúdo bíblico público | Não faz parte da sessão | Não por padrão | O conteúdo não pertence a uma identidade local |
| Preferências globais do app | Não faz parte da sessão | Não por padrão | Devem sobreviver ao logout, salvo decisão futura |
| Hinos e versículos salvos | Sim | Sim | Devem ser removidos do dispositivo ao encerrar a sessão |

Uma sessão é considerada válida quando o nome salvo existe, não está vazio
e atende às regras de validação de nome completo. Se o valor estiver
ausente ou inválido, o app deverá tratar a pessoa como desconectada.

### 3.2. Armazenamento

Para o nome, o caminho da foto e outros valores pequenos e não sensíveis,
é usado o pacote `shared_preferences`. Os bytes da foto são copiados para
o diretório privado de suporte do aplicativo, obtido com `path_provider`;
o app não depende do caminho temporário retornado pela galeria.

Esse armazenamento:

- Persiste valores entre encerramentos e reinicializações do app.
- Não sincroniza dados entre dispositivos.
- É removido quando os dados do app são apagados ou quando ele é
  desinstalado.
- Não é armazenamento criptografado nem deve ser usado para senhas,
  tokens ou segredos.

Embora seja comum chamar isso de “cache”, a sessão será tratada como
**preferência/estado local persistente**, e não como cache temporário que
pode ser descartado pelo sistema operacional.

### 3.3. Limite de segurança

Como o login continua mockado, os dados locais podem ser modificados ou
removidos por alguém com acesso ao dispositivo. A presença do nome salvo
apenas permite restaurar a experiência da sessão.

Este mecanismo não deve ser usado para proteger dados confidenciais ou
autorizar operações em serviços remotos. Se o app passar a usar
autenticação real, tokens e credenciais deverão seguir uma estratégia
segura própria; a senha não deve ser persistida.

## 4. Responsabilidades na Arquitetura

A persistência pertence à feature `authentication_screen`, porque os
dados descrevem a sessão e o perfil autenticado localmente. Não será
criada uma feature separada de sessão nesta etapa.

A entidade que representa o usuário autenticado (`AppUser`) é
**compartilhada entre múltiplas features** (autenticação, home e, no
futuro, perfil/configurações). Por esse motivo, ela vive em
`core/domain/entities/` como um ponto único de verdade, e não dentro de
uma feature específica. As demais camadas da feature de autenticação
(datasource, repositório, casos de uso) permanecem dentro de
`authentication_screen`.

Estrutura implementada:

```text
lib/core/domain/entities/
  app_user.dart                  ← entidade compartilhada do usuário

lib/features/authentication_screen/
  application/
    ports/
      authentication_repository.dart
    use_cases/
      sign_in_with_email_use_case.dart  ← nome de arquivo legado
      restore_session_use_case.dart
      save_profile_photo_use_case.dart
      sign_out_use_case.dart
  data/
    datasources/
      local_session_data_source.dart
      shared_preferences_local_session_data_source.dart
    repositories/
      local_authentication_repository.dart
```

Essa estrutura está implementada. O `SignInUseCase` ainda reside no
arquivo legado `sign_in_with_email_use_case.dart`; o nome da classe e o
fluxo já trabalham com nome completo, e a renomeação do arquivo pode ser
feita em uma limpeza posterior.

O `LocalSessionDataSource` centraliza as chaves
`verbum.auth.session.full_name` e
`verbum.auth.session.profile_photo_path`, além de copiar e remover a foto
do diretório privado do aplicativo.

Responsabilidades:

- **Presentation:** coleta os dados do formulário e apresenta os estados
  de carregamento e erro. Não lê nem grava `SharedPreferences`
  diretamente.
- **Application:** define as operações de entrar, restaurar, atualizar a
  foto e encerrar a sessão através de casos de uso e contratos.
- **Domain (core):** a entidade `AppUser` representa o usuário
  autenticado localmente com os dados necessários à aplicação, sem
  conhecer a biblioteca de armazenamento. Por ser compartilhada, fica
  em `core/domain/entities/`.
- **Data:** implementa o acesso local e o contrato do repositório.
- **App:** compõe os módulos, coordena a navegação global e entrega
  callbacks entre telas. Não deixa uma feature acessar os arquivos
  internos de outra.

## 5. Operações Implementadas

### 5.1. Criar sessão após o login

1. A pessoa informa nome completo e senha na tela de login.
2. Os validadores atuais verificam os campos.
3. O caso de uso executa o fluxo de login mockado.
4. Após sucesso, o repositório salva somente o nome completo normalizado.
5. A tela sinaliza o sucesso ao nível `app`.
6. O router mantém o usuário atual em memória e abre a Home.

A foto é selecionada posteriormente na Biblioteca, copiada para o
armazenamento privado do app e associada à sessão ativa. A miniatura da
barra superior e o avatar da Biblioteca observam o mesmo estado.

O app só deverá navegar para a Home depois que a gravação local terminar
com sucesso. A senha pode permanecer na memória apenas durante o envio do
formulário e não deverá ser escrita no armazenamento local ou em logs.

### 5.2. Restaurar sessão ao iniciar

1. O app apresenta a splash.
2. Ao concluir a animação, o nível `app` solicita a restauração da sessão.
3. O repositório lê e valida o nome salvo e recupera o caminho da foto,
   se o arquivo ainda existir.
4. Se houver uma sessão válida, o router atualiza o usuário em memória e
   navega para a Home.
5. Se não houver sessão válida, navega para o login.
6. Se houver dados incompletos ou inválidos, o repositório tenta remover
   o nome inválido e segue para o login.
7. Se a leitura falhar, o router segue para o login sem interromper a
   inicialização.

A splash deve continuar responsável pela apresentação da animação. A
decisão de navegação deve ser coordenada pelo `app` usando o resultado do
caso de uso, sem fazer a splash acessar diretamente o datasource.

### 5.3. Encerrar sessão

1. O botão **Sair do app** continua apresentado na Biblioteca.
2. A Biblioteca abre o diálogo compartilhado de confirmação.
3. Se a pessoa cancelar, a sessão permanece ativa.
4. Se confirmar, a Biblioteca dispara um callback recebido pela
   composição do app.
5. O `app` remove os hinos e versículos salvos através do serviço da
   Biblioteca.
6. O `app` chama o caso de uso de encerramento de sessão; o repositório
   remove o nome, o caminho e o arquivo local da foto.
7. Após as remoções, o `app` limpa o usuário e a miniatura mantidos em
   memória e navega para
   o login, removendo as rotas anteriores.

A lógica de persistência não deverá ficar dentro do botão compartilhado
nem fazer a Biblioteca importar a implementação interna da feature de
autenticação. Se a remoção falhar, a sessão não deverá ser apresentada
como encerrada; o app deve informar o erro e permitir uma nova tentativa.

## 6. Contrato de Repositório

O contrato de autenticação cobre as operações locais:

```dart
abstract interface class AuthenticationRepository {
  Future<void> signIn({
    required String fullName,
    required String password,
  });

  Future<AppUser?> restoreSession();

  Future<String> saveProfilePhoto(String sourcePath);

  Future<void> signOut();
}
```

`restoreSession` retorna um `AppUser` (entidade compartilhada em
`core/domain/entities/`) somente quando houver uma sessão válida. O
contrato não expõe `SharedPreferences` nem outros detalhes de
implementação.

O datasource local oferece operações equivalentes a:

```dart
Future<void> saveFullName(String fullName);
Future<String?> readFullName();
Future<String> saveProfilePhoto(String sourcePath);
Future<String?> readProfilePhotoPath();
Future<void> clearSession();
```

`restoreSession` inclui o caminho da foto no `AppUser` quando o arquivo
local ainda existe. Se o arquivo estiver ausente, o caminho inválido é
removido e a sessão continua válida sem foto.

## 7. Composição e Navegação

`AuthenticationModule`, criado por `AppDependencies`, compõe o datasource,
repositório e casos de uso da sessão. A mesma instância do módulo é usada
pelo `AppRouter` durante a restauração, o login e o logout.

O `AppRouter`, como coordenador no nível `app`:

- Executa a restauração após a splash.
- Mantém o `AppUser` atual em memória para alimentar as telas que precisam
  dele.
- Mantém o caminho da foto em um `ValueNotifier` compartilhado pela
  Biblioteca e pelo `AppShell`, para sincronizar o avatar grande e a
  miniatura da barra superior.
- Abre a Home quando a restauração tiver sucesso.
- Abre o login quando não houver sessão.
- Fornece à Biblioteca uma ação de logout que execute o caso de uso e
  depois faça a navegação.

As features não devem navegar para arquivos ou páginas internas umas das
outras. A navegação e a comunicação entre `authentication_screen`,
`splash_screen` e `library_screen` continuam sendo coordenadas em `app/`.

## 8. Retenção dos Dados

O logout remove os dados da sessão e os dados pessoais da Biblioteca.

Comportamento atual:

- **Remover:** nome completo, estado local da sessão, arquivo/caminho da
  foto de perfil, hinos salvos e versículos salvos.
- **Não remover por padrão:** preferências globais e conteúdo bíblico
  público em cache.
- **Ainda não persistir:** progresso de leitura. O card “Sua jornada”
  continua usando valores demonstrativos.

Cada repositório remove suas próprias chaves. O logout não limpa
preferências globais nem usa uma operação genérica para apagar todo o
armazenamento do app.

## 9. Tratamento de Falhas

- **Chave ausente:** interpretar como sessão inexistente e abrir o login.
- **Nome vazio ou inválido:** limpar a entrada inválida e abrir o login.
- **Falha ao ler durante a inicialização:** não travar o app; o router
  segue para o login.
- **Falha ao salvar após o login:** não abrir a Home como se a sessão
  persistida tivesse sido criada; apresentar uma mensagem recuperável.
- **Falha ao persistir a foto:** manter o avatar anterior e informar que a
  foto não pôde ser atualizada.
- **Falha ao remover favoritos ou sessão durante o logout:** manter a
  pessoa na tela atual, informar o erro e não afirmar que o logout foi
  concluído.

Erros técnicos podem ser registrados para diagnóstico sem incluir senha
ou outros dados sensíveis.

## 10. Testes

Os testes existentes cobrem:

- Persistência do nome somente após sucesso do login mockado.
- Restauração de nome válido e remoção de nome inválido.
- Cópia do arquivo da foto para o armazenamento privado, restauração do
  caminho e remoção do arquivo ao limpar a sessão.
- Remoção da chave de sessão sem apagar preferências fora da sessão.
- Remoção das chaves de hinos e versículos salvos, sem apagar outras
  preferências do app.
- Sincronização da miniatura da barra com o caminho atual da foto.
- Diálogo de confirmação na Biblioteca, incluindo cancelamento.
- Inicialização sem sessão e restauração para a Home com sessão válida.

Ainda é desejável acrescentar testes para falhas de leitura/escrita e
para o retorno de erro do logout, que deve manter a pessoa na Biblioteca.

## 11. Implementação

1. `shared_preferences` persiste os dados pequenos da sessão e os
   favoritos; `path_provider` fornece o diretório privado da foto.
2. `AppUser`, o contrato de autenticação, datasource local, repositório e
   casos de uso de restauração/logout estão implementados.
3. O login persiste o nome depois do sucesso do fluxo mockado.
4. `AppDependencies` cria o módulo de autenticação e o `AppRouter`
   coordena restauração, navegação e logout.
5. A Biblioteca usa o diálogo compartilhado em
   `lib/shared/widgets/dialogs/confirmation_dialog.dart`.
6. O seletor salva a foto através da feature de autenticação; o `AppRouter`
   atualiza o estado observado pela barra superior e pela Biblioteca.
7. Testes cobrem persistência, restauração, sincronização visual,
   confirmação e limpeza dos dados pessoais, preservando preferências
   globais.

## 12. Critérios de Aceite

- O app continua abrindo o login na primeira execução, sem sessão salva.
- Um login mockado bem-sucedido persiste o nome, mas nunca a senha.
- Fechar e reabrir o app com uma sessão válida leva à Home.
- A Home mostra o nome restaurado.
- A foto selecionada reaparece na Biblioteca e na barra superior após
  reiniciar o app.
- O botão da Biblioteca encerra a sessão, limpa os dados definidos e
  retorna ao login.
- Falhas de persistência não deixam a navegação em um estado inconsistente.
- A camada de apresentação não acessa diretamente `SharedPreferences`.
- As features permanecem desacopladas e a composição continua em `app/`.

## 13. Referências

- `Docs/feature_first_architecture.md`
- `lib/core/domain/entities/app_user.dart`
- `lib/features/authentication_screen/`
- `lib/features/splash_screen/`
- `lib/features/library_screen/`
- `lib/app/di/app_dependencies.dart`
- `lib/app/router/app_router.dart`
