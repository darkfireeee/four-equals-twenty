enum AppLang { fr, en }

class AppStrings {
  final AppLang lang;
  const AppStrings(this.lang);

  bool get isFr => lang == AppLang.fr;

  String get appTitle => '4=20';
  String get subtitleModes => '4≠20';
  String get modesScreenHeader => isFr
      ? '4=20 est un jeu de logique gratuit et sans publicité. Tous les modes supplémentaires sont débloqués.'
      : '4=20 is a free logic puzzle game without ads. All extra game modes are unlocked.';
  String get modesFooter => isFr
      ? 'Choisissez un mode pour jouer à votre rythme — aucune limite, aucun chrono.'
      : 'Pick any mode and play at your own pace — no timer, no pressure.';

  String get difficulty => isFr ? 'Difficulté' : 'Difficulty';
  String played(int done, int total) =>
      isFr ? 'Joués $done/$total' : 'Played $done/$total';

  String levelLabel(int level, int total) => '$level / $total';
  String levelShort(int level) => isFr ? 'Niveau : $level' : 'Level: $level';
  String numbersLine(String raw, String sorted) =>
      isFr ? 'Chiffres : $raw ($sorted)' : 'Number: $raw ($sorted)';
  String lastSolutionLine(String expr) =>
      isFr ? 'Dernière solution : $expr' : 'Your last solution: $expr';
  String solutionsSeenCount(int count) => isFr
      ? 'Aides utilisées : $count'
      : 'You have seen a solution $count times';

  String get mainModeBadge => isFr ? 'MODE PRINCIPAL' : 'MAIN MODE';
  String get extraModesTitle => isFr ? 'Modes 4≠20' : '4≠20 Modes';
  String get allModesButton => isFr ? 'Modes de jeu (4≠20)' : 'Game modes (4≠20)';
  String get selectLevel => isFr ? 'Niveaux' : 'Levels';
  String get settings => isFr ? 'Paramètres' : 'Settings';
  String get howToPlay => isFr ? 'Comment jouer' : 'How to play';
  String get resetLevel => isFr ? 'Effacer' : 'Clear';
  String get hint => isFr ? 'Aide' : 'Help';
  String get solutionTitle => isFr ? 'Solution :' : 'Solution:';
  String get nextLevel => isFr ? 'Niveau suivant' : 'Next level';
  String get skipLevel => isFr ? 'Niveau suivant →' : 'Skip level →';
  String get wellDone => isFr ? 'Bravo !' : 'Well done!';

  String get tapHintOnboarding => isFr
      ? 'Glissez les symboles entre les chiffres (ou touchez)'
      : 'Drag symbols between numbers (or tap)';
  String get pickOpenParenTip => isFr
      ? 'Touchez ou glissez ( avant un chiffre'
      : 'Tap or drag ( before a number';
  String get pickCloseParenTip => isFr
      ? 'Touchez ou glissez ) après un chiffre'
      : 'Tap or drag ) after a number';

  String get hintClueBtn => isFr ? 'Indice' : 'Clue';
  String get hintPlaceOneBtn => isFr ? 'Placer un coup' : 'Place a move';
  String get hintRevealBtn => isFr ? 'Montrer' : 'Show me';
  String get hintApplyBtn => isFr ? 'Appliquer' : 'Apply';
  String get close => isFr ? 'Fermer' : 'Close';
  String get cancel => isFr ? 'Annuler' : 'Cancel';

  String get hintNeedHelpPrompt => isFr
      ? 'Besoin d’un coup de pouce pour avancer ?'
      : 'Need a nudge to move forward?';

  String hintParensRequired(bool required) => required
      ? (isFr
          ? 'Parenthèses ( ) nécessaires.'
          : 'Parentheses ( ) are required.')
      : (isFr
          ? 'Résolvable sans parenthèses.'
          : 'Solvable without parentheses.');

  String hintStartWith(int firstDigit, String firstOp) => isFr
      ? 'Début possible : $firstDigit $firstOp …'
      : 'Possible start: $firstDigit $firstOp …';

  String get divisionByZero => isFr ? 'Division par 0' : 'Division by 0';
  String get openParenIncomplete =>
      isFr ? 'Placez la parenthèse manquante' : 'Place the matching bracket';

  // Audio & Visual Settings
  String get musicAmbient => isFr ? 'Musique paisible' : 'Calm ambient music';
  String get musicAmbientDesc => isFr
      ? 'Fond sonore doux et relaxant (désactivable)'
      : 'Gentle relaxing background soundtrack';
  String get soundEffects => isFr ? 'Sons & victoire' : 'Piece & victory sounds';
  String get soundEffectsDesc => isFr
      ? 'Sons tactiles des pièces et mélodie de réussite'
      : 'Tactile piece audio and solution chime';
  String get backgroundStyle => isFr ? 'Fond d’écran' : 'Background';
  List<String> get sceneNames => isFr
      ? const ['Varié', 'Montagnes', 'Dunes', 'Océan', 'Forêt', 'Collines']
      : const ['Varied', 'Mountains', 'Dunes', 'Ocean', 'Forest', 'Hills'];

  String get themeDark => isFr ? 'Thème sombre (Nuit)' : 'Dark theme (Night)';
  String get themeLight => isFr ? 'Thème clair (Papier)' : 'Light theme (Paper)';
  String get showLiveValue => isFr ? 'Afficher le résultat actuel' : 'Show live result';
  String get showLiveValueDesc => isFr
      ? 'Affiche la valeur calculée dans le ciel lorsque les 3 symboles sont posés'
      : 'Shows the evaluated result once all 3 operators are placed';
  String get haptics => isFr ? 'Vibrations douces' : 'Soft haptics';
  String get language => isFr ? 'Langue' : 'Language';
  String get resetModeProgress =>
      isFr ? 'Réinitialiser ce mode' : 'Reset current mode';
  String get resetConfirmTitle =>
      isFr ? 'Réinitialiser la progression ?' : 'Reset progress?';
  String resetConfirmBody(String modeTitle) => isFr
      ? 'Voulez-vous effacer votre progression pour le mode $modeTitle ?'
      : 'Clear all completed levels for mode $modeTitle?';
  String get reset => isFr ? 'Réinitialiser' : 'Reset';

  // Cross-device Backup & Restore
  String get backupTitle =>
      isFr ? 'Sauvegarde & Transfert' : 'Backup & Transfer';
  String get backupSubtitle => isFr
      ? 'Transférez votre progression sur un autre téléphone sans rien perdre'
      : 'Transfer your progress to another phone without starting over';
  String backupProgressSummary(int done, int total) => isFr
      ? 'Progression actuelle : $done / $total niveaux résolus'
      : 'Current progress: $done / $total levels solved';
  String get backupExportHeading =>
      isFr ? 'Exporter ma progression' : 'Export my progress';
  String get backupImportHeading =>
      isFr ? 'Restaurer sur ce téléphone' : 'Restore on this phone';
  String get backupCopyCode => isFr ? 'Copier le code' : 'Copy code';
  String get backupShare => isFr ? 'Partager' : 'Share';
  String get backupSaveFile => isFr ? 'Fichier .4e20' : 'Save .4e20';
  String get backupOpenFile =>
      isFr ? 'Importer un fichier (.4e20)' : 'Import backup file (.4e20)';
  String get backupPasteHint => isFr
      ? 'Collez votre code 4E20:... ici'
      : 'Paste your 4E20:... code here';
  String get backupPasteBtn => isFr ? 'Coller' : 'Paste';
  String get backupRestoreBtn => isFr ? 'Restaurer' : 'Restore';
  String get backupMergeToggle =>
      isFr ? 'Fusionner avec la progression locale' : 'Merge with local progress';
  String get backupCopiedMsg => isFr
      ? 'Code de sauvegarde copié ! Envoyez-le vous (WhatsApp, Notes, mail) pour le coller sur votre autre téléphone.'
      : 'Backup code copied! Send it to yourself to paste on your other phone.';
  String get backupSavedFileMsg => isFr
      ? 'Fichier de sauvegarde enregistré avec succès !'
      : 'Backup file saved successfully!';
  String backupRestoredMsg(int count) => isFr
      ? 'Progression restaurée ! ($count niveaux enregistrés)'
      : 'Progress restored! ($count solved levels synced)';
  String get backupInvalidMsg => isFr
      ? 'Code ou fichier de sauvegarde invalide.'
      : 'Invalid backup code or file.';
  String get backupAutoNote => isFr
      ? 'La sauvegarde automatique Google Android est également activée sur l’application.'
      : 'Android Google Auto Backup is also enabled automatically.';

  // Rules modal
  String ruleObjective(int target) => isFr
      ? 'Utilisez les 4 chiffres donnés et les symboles disponibles pour obtenir $target.'
      : 'Use the 4 given numbers and available symbols to reach $target.';
  String get ruleOrder => isFr
      ? 'Glissez librement les chiffres pour les réorganiser, ou touchez deux chiffres pour les échanger.'
      : 'Freely drag numbers to reorder them, or tap two numbers to swap.';
  String get ruleOps => isFr
      ? 'Glissez librement +, −, ×, ÷ entre les chiffres (ou touchez un symbole). Glissez un symbole posé hors de la ligne pour le retirer.'
      : 'Freely drag +, −, ×, ÷ between numbers (or tap a symbol). Drag a placed symbol off to remove it.';
  String get ruleParens => isFr
      ? 'Glissez ( et ) séparément pour encadrer 2 ou 3 chiffres consécutifs. La priorité standard (× et ÷ avant + et −) s’applique.'
      : 'Drag ( and ) separately to group 2 or 3 adjacent numbers. Standard order of operations applies.';
  String get ruleRestricted => isFr
      ? 'Certains niveaux désactivent un ou plusieurs symboles pour enrichir le défi.'
      : 'Some levels disable one or more symbols for an extra logic twist.';

  String get randomModeTitle => isFr ? 'Entraînement libre' : 'Endless practice';
  String get newRandomPuzzle => isFr ? 'Nouveau puzzle' : 'New puzzle';
  String get solvedCount => isFr ? 'Résolus' : 'Solved';
}
