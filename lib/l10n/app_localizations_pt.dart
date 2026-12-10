// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appTitle => 'Seaman';

  @override
  String get addEngine => 'Adicionar mecanismo de pesquisa';

  @override
  String get searchHint => 'Pesquisar';

  @override
  String get sortTooltip => 'Ordenar';

  @override
  String get sortByName => 'Ordenar por nome';

  @override
  String get sortByAlias => 'Ordenar por alias';

  @override
  String get editAction => 'Editar';

  @override
  String get deleteAction => 'Excluir';

  @override
  String get loading => 'Carregando…';

  @override
  String get emptyTitle => 'Nenhum mecanismo de pesquisa';

  @override
  String get emptyMessage =>
      'Adicione um mecanismo de pesquisa para gerenciá-lo aqui.';

  @override
  String get noResultsTitle => 'Nenhum mecanismo encontrado';

  @override
  String noResultsMessage(String query) {
    return 'Nada corresponde a “$query”.';
  }

  @override
  String get clearSearch => 'Limpar pesquisa';

  @override
  String get loadFailedTitle =>
      'Não foi possível carregar seus mecanismos de pesquisa';

  @override
  String get storageUnsupportedVersion =>
      'O arquivo de dados foi salvo por uma versão mais nova do Seaman.';

  @override
  String storageDamaged(String detail) {
    return 'O arquivo de dados está danificado e não pode ser lido ($detail).';
  }

  @override
  String storageReadFailed(String detail) {
    return 'Não foi possível ler o arquivo de dados: $detail';
  }

  @override
  String storageWriteFailed(String detail) {
    return 'Não foi possível salvar as alterações: $detail';
  }

  @override
  String dataFile(String path) {
    return 'Arquivo: $path';
  }

  @override
  String get retry => 'Tentar novamente';

  @override
  String get openFolder => 'Abrir pasta';

  @override
  String get openFolderFailed => 'Não foi possível abrir a pasta.';

  @override
  String get moveAside => 'Começar com uma coleção vazia';

  @override
  String get moveAsideConfirmTitle => 'Começar com uma coleção vazia?';

  @override
  String get moveAsideConfirmMessage =>
      'O arquivo atual será renomeado e mantido na mesma pasta, para que ainda possa ser recuperado.';

  @override
  String get moveAsideConfirm => 'Renomear e começar vazio';

  @override
  String movedAside(String path) {
    return 'O arquivo anterior foi mantido como $path.';
  }

  @override
  String engineCreated(String name) {
    return '“$name” adicionado';
  }

  @override
  String engineUpdated(String name) {
    return '“$name” salvo';
  }

  @override
  String engineDeleted(String name) {
    return '“$name” excluído';
  }

  @override
  String get engineNotFound =>
      'Este mecanismo de pesquisa não existe mais. A lista foi atualizada.';

  @override
  String deleteConfirmTitle(String name) {
    return 'Excluir “$name”?';
  }

  @override
  String get deleteConfirmMessage =>
      'Ele será removido do Seaman. Navegadores onde ele já foi adicionado não são alterados.';

  @override
  String get cancel => 'Cancelar';

  @override
  String get save => 'Salvar';

  @override
  String get discard => 'Descartar';

  @override
  String get discardTitle => 'Descartar alterações?';

  @override
  String get discardMessage =>
      'As alterações feitas neste mecanismo de pesquisa serão perdidas.';

  @override
  String get formTitleNew => 'Novo mecanismo de pesquisa';

  @override
  String get formTitleEdit => 'Editar mecanismo de pesquisa';

  @override
  String get fieldName => 'Nome';

  @override
  String get fieldAlias => 'Alias';

  @override
  String get fieldAliasHelper =>
      'Palavra-chave digitada antes dos termos de pesquisa, como @gh.';

  @override
  String get fieldUrl => 'URL de pesquisa';

  @override
  String fieldUrlHelper(String placeholder) {
    return 'Escreva $placeholder onde entram os termos de pesquisa.';
  }

  @override
  String get fieldDescription => 'Descrição (opcional)';

  @override
  String get fieldIcon => 'URL do ícone (opcional)';

  @override
  String get fieldIconHelper =>
      'Uma URL http(s) ou data:. Só ícones data: são exibidos no Seaman; nada é baixado.';

  @override
  String get testTitle => 'Testar';

  @override
  String get testTerms => 'Termos de pesquisa';

  @override
  String get testOpen => 'Abrir no navegador';

  @override
  String get testOpenFailed => 'Não foi possível abrir o navegador.';

  @override
  String get nameRequired => 'Informe um nome.';

  @override
  String get aliasRequired => 'Informe um alias.';

  @override
  String get aliasMissingPrefix => 'O alias deve começar com @.';

  @override
  String get aliasEmptyAfterPrefix => 'Adicione uma palavra-chave depois do @.';

  @override
  String get aliasContainsWhitespace => 'O alias não pode conter espaços.';

  @override
  String get aliasDuplicate => 'Outro mecanismo de pesquisa já usa este alias.';

  @override
  String get urlRequired => 'Informe a URL de pesquisa.';

  @override
  String get urlContainsWhitespace => 'A URL não pode conter espaços.';

  @override
  String urlMissingPlaceholder(String placeholder) {
    return 'A URL deve conter $placeholder.';
  }

  @override
  String get urlInvalid => 'Informe uma URL completa, começando com https://.';

  @override
  String get urlUnsupportedScheme => 'Só URLs http e https são aceitas.';

  @override
  String get urlMissingHost =>
      'A URL precisa de um nome de host, como example.com.';

  @override
  String get iconInvalid => 'Informe uma URL completa.';

  @override
  String get iconUnsupportedScheme => 'Só URLs http, https e data são aceitas.';

  @override
  String get mainMenuTooltip => 'Menu principal';

  @override
  String get exportMozillaPolicy => 'Exportar política do Firefox…';

  @override
  String get exportTitle => 'Exportar política do Firefox';

  @override
  String get exportIntro =>
      'Cria um arquivo policies.json que adiciona os mecanismos selecionados ao Firefox. O navegador não é alterado: você escolhe onde salvar o arquivo e como instalá-lo.';

  @override
  String get selectAll => 'Selecionar todos';

  @override
  String get selectNone => 'Desmarcar todos';

  @override
  String exportSelectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mecanismos selecionados',
      one: '1 mecanismo selecionado',
      zero: 'Nenhum mecanismo selecionado',
    );
    return '$_temp0';
  }

  @override
  String exportDuplicateNames(String names) {
    return 'O Firefox identifica mecanismos de pesquisa pelo nome. Renomeie ou desmarque os que têm o mesmo nome: $names';
  }

  @override
  String get exportChooseFile => 'Escolher arquivo…';

  @override
  String get exportConfirmButton => 'Exportar';

  @override
  String get exportMergeTitle => 'Atualizar o arquivo de política existente?';

  @override
  String exportMergeMessage(String file) {
    return '$file já existe. O Seaman vai atualizar os mecanismos de pesquisa dele e manter todo o resto.';
  }

  @override
  String exportMergeSummary(
    int added,
    int replaced,
    int keptEngines,
    int keptPolicies,
  ) {
    return 'Adicionados: $added · Substituídos: $replaced · Outros mecanismos mantidos: $keptEngines · Outras políticas mantidas: $keptPolicies';
  }

  @override
  String exportMergeBackup(String file) {
    return 'A versão atual será mantida como $file.';
  }

  @override
  String get exportMergeConfirm => 'Atualizar arquivo';

  @override
  String get exportFailedTitle => 'Não foi possível exportar a política';

  @override
  String policyUnreadable(String detail) {
    return 'Não foi possível ler o arquivo existente: $detail';
  }

  @override
  String policyInvalid(String detail) {
    return 'O arquivo existente não é uma política que o Seaman consiga atualizar com segurança ($detail). Escolha outro nome ou local.';
  }

  @override
  String policyUnwritable(String detail) {
    return 'Não foi possível salvar o arquivo: $detail. Se você escolheu uma pasta do sistema, salve na sua pasta pessoal e copie com permissão de administrador.';
  }

  @override
  String get close => 'Fechar';

  @override
  String get instructionsTitle => 'Instalar a política';

  @override
  String get instructionsSaved => 'A política foi salva em:';

  @override
  String get instructionsWhere =>
      'Copie para o local que o navegador lê. Isso exige permissão de administrador, e o navegador precisa ser reiniciado.';

  @override
  String get instructionsFirefoxPackage =>
      'Firefox dos pacotes da sua distribuição';

  @override
  String get instructionsFirefoxPackageAlt =>
      'Se esse arquivo não existir, o Firefox lê distribution/policies.json na pasta de instalação. Só um deles é usado, nunca os dois:';

  @override
  String get instructionsFlatpak =>
      'Firefox Flatpak (instalação do sistema ou do usuário)';

  @override
  String get instructionsNixos => 'NixOS';

  @override
  String get instructionsNixosHint =>
      'O /etc é gerenciado pela configuração do sistema. Deixe o arquivo ao lado do configuration.nix. Para o Firefox:';

  @override
  String get instructionsZen => 'Zen Browser';

  @override
  String get instructionsZenHint =>
      'Local lido pelo Zen 1.25 (verificado no próprio navegador; a documentação do Zen não o menciona):';

  @override
  String get instructionsNixosZen => 'Para o Zen:';

  @override
  String get instructionsOther =>
      'Snap e outros navegadores baseados no Firefox';

  @override
  String get instructionsOtherHint =>
      'Ainda não verificado. Navegadores baseados no Firefox costumam ler /etc/<nome do navegador>/policies/policies.json ou distribution/policies.json na pasta de instalação; consulte a documentação do navegador.';

  @override
  String get instructionsVerify =>
      'Para conferir, reinicie o navegador e abra about:policies. Os mecanismos aparecem em Configurações > Pesquisa.';

  @override
  String get instructionsManaged =>
      'Mecanismos adicionados por política são carregados do arquivo toda vez que o navegador inicia: para alterá-los, exporte de novo e substitua o arquivo; removê-los do arquivo os remove do navegador.';

  @override
  String get importMozilla => 'Importar do Firefox ou do Zen…';

  @override
  String get importPickConfirm => 'Abrir';

  @override
  String get importFileType =>
      'Configurações de pesquisa do Firefox (search.json.mozlz4)';

  @override
  String get importFailedTitle => 'Não foi possível importar';

  @override
  String importUnreadable(String details) {
    return 'Não foi possível ler o arquivo: $details';
  }

  @override
  String get importTooLarge =>
      'O arquivo é grande demais para ser um arquivo de configurações de pesquisa do Firefox.';

  @override
  String get importCorrupt =>
      'O arquivo está danificado e não pôde ser descompactado.';

  @override
  String get importNotSearchFile =>
      'Este não é um arquivo de configurações de pesquisa do Firefox. Escolha search.json.mozlz4 na pasta de um perfil do Firefox ou do Zen.';

  @override
  String get importNoEngines => 'O arquivo não tem mecanismos de pesquisa.';

  @override
  String get importTitle => 'Importar mecanismos de pesquisa';

  @override
  String importSource(String file) {
    return 'De $file';
  }

  @override
  String importUntestedVersion(String version) {
    return 'Este arquivo usa a versão $version do formato, que não foi testada com o Seaman. Confira os mecanismos antes de importá-los.';
  }

  @override
  String get importNoneImportable =>
      'Nenhum dos mecanismos deste arquivo pode ser importado.';

  @override
  String get importStatusNew => 'Novo';

  @override
  String get importStatusIdentical => 'Já está na sua coleção';

  @override
  String importStatusConflict(String name) {
    return 'O alias é usado por “$name”';
  }

  @override
  String importStatusReplaces(String name) {
    return 'Substitui “$name”, que usa este alias';
  }

  @override
  String get importProblemDuplicate =>
      'Outro mecanismo selecionado tem o mesmo alias';

  @override
  String get importProblemChanged => 'Sua coleção mudou; revise este mecanismo';

  @override
  String get importAddPrefix => 'Adicionar @';

  @override
  String importAddPrefixTooltip(String alias) {
    return 'Mudar o alias para $alias';
  }

  @override
  String get importEditTooltip => 'Editar antes de importar';

  @override
  String importSummary(int create, int replace) {
    return '$create novos · $replace substituídos';
  }

  @override
  String importButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Importar ($count)',
      zero: 'Importar',
    );
    return '$_temp0';
  }

  @override
  String get importChangedSince =>
      'Sua coleção mudou depois que esta prévia foi aberta. Revise a seleção e tente de novo.';

  @override
  String importSkippedTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mecanismos não podem ser importados',
      one: '1 mecanismo não pode ser importado',
    );
    return '$_temp0';
  }

  @override
  String get importSkipNotUser =>
      'Embutido, ou adicionado por política ou extensão';

  @override
  String get importSkipNoUrl => 'Sem endereço de pesquisa';

  @override
  String get importSkipPost =>
      'Envia pesquisas com POST, que o Seaman não suporta';

  @override
  String get importDoneTitle => 'Importação concluída';

  @override
  String importDoneCreated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mecanismos adicionados',
      one: '1 mecanismo adicionado',
      zero: 'Nenhum mecanismo adicionado',
    );
    return '$_temp0';
  }

  @override
  String importDoneReplaced(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count substituídos',
      one: '1 substituído',
      zero: 'Nenhum substituído',
    );
    return '$_temp0';
  }

  @override
  String importDoneSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ignorados',
      one: '1 ignorado',
      zero: 'Nenhum ignorado',
    );
    return '$_temp0';
  }

  @override
  String importDoneRejected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count não puderam ser importados',
      one: '1 não pôde ser importado',
      zero: 'Todos puderam ser importados',
    );
    return '$_temp0';
  }

  @override
  String get importBackup => 'Importar backup…';

  @override
  String get exportBackup => 'Exportar backup…';

  @override
  String get backupFileType => 'Backup do Seaman (JSON)';

  @override
  String get backupExportConfirm => 'Salvar';

  @override
  String get backupReplaceTitle => 'Substituir o arquivo existente?';

  @override
  String backupReplaceMessage(String file, String backup) {
    return '$file já existe e será substituído. A versão atual será mantida como $backup.';
  }

  @override
  String get backupReplaceConfirm => 'Substituir';

  @override
  String backupSaved(int count, String file) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mecanismos salvos em $file',
      one: '1 mecanismo salvo em $file',
    );
    return '$_temp0';
  }

  @override
  String get backupFailedTitle => 'Não foi possível salvar o backup';

  @override
  String backupUnwritable(String details) {
    return 'Não foi possível gravar o arquivo: $details';
  }

  @override
  String get backupTooLarge =>
      'O arquivo é grande demais para ser um backup do Seaman.';

  @override
  String get backupNotBackup =>
      'Este não é um backup do Seaman. Escolha um arquivo salvo com Exportar backup.';

  @override
  String backupNewerVersion(String version) {
    return 'Este backup usa a versão $version do formato, de uma versão mais nova do Seaman. Atualize o Seaman para importá-lo.';
  }

  @override
  String backupDamaged(String details) {
    return 'O backup está danificado: $details';
  }

  @override
  String get windowMaximize => 'Maximizar';

  @override
  String get windowMinimize => 'Minimizar';

  @override
  String get windowRestore => 'Restaurar';
}
