enum AppLang {
  en('en', 'English', 'EN', false),
  fr('fr', 'Français', 'FR', false),
  es('es', 'Español', 'ES', false),
  de('de', 'Deutsch', 'DE', false),
  pt('pt', 'Português', 'PT', false),
  it('it', 'Italiano', 'IT', false),
  ja('ja', '日本語', '日本語', false),
  ar('ar', 'العربية', 'عربي', true);

  final String code;
  final String nativeName;
  final String shortLabel;
  final bool isRtl;

  const AppLang(this.code, this.nativeName, this.shortLabel, this.isRtl);

  static AppLang fromCode(String? code) {
    if (code == null) return AppLang.en;
    final lower = code.toLowerCase();
    for (final l in AppLang.values) {
      if (l.code == lower || lower.startsWith('${l.code}_') || lower.startsWith('${l.code}-')) {
        return l;
      }
    }
    return AppLang.en;
  }
}

class AppStrings {
  final AppLang lang;
  const AppStrings(this.lang);

  T _t<T>({
    required T en,
    required T fr,
    required T es,
    required T de,
    required T pt,
    required T it,
    required T ja,
    required T ar,
  }) {
    switch (lang) {
      case AppLang.en: return en;
      case AppLang.fr: return fr;
      case AppLang.es: return es;
      case AppLang.de: return de;
      case AppLang.pt: return pt;
      case AppLang.it: return it;
      case AppLang.ja: return ja;
      case AppLang.ar: return ar;
    }
  }

  String get appTitle => '4=20';
  String get subtitleModes => '4≠20';

  String get modesScreenHeader => _t(
    en: '4=20 is a free logic puzzle game without ads. All extra game modes are unlocked.',
    fr: '4=20 est un jeu de logique gratuit et sans publicité. Tous les modes supplémentaires sont débloqués.',
    es: '4=20 es un juego de lógica gratuito y sin anuncios. Todos los modos extra están desbloqueados.',
    de: '4=20 ist ein kostenloses Logikspiel ohne Werbung. Alle Zusatzmodi sind freigeschaltet.',
    pt: '4=20 é um jogo de lógica gratuito e sem anúncios. Todos os modos extras estão desbloqueados.',
    it: '4=20 è un gioco di logica gratuito e senza pubblicità. Tutte le modalità extra sono sbloccate.',
    ja: '4=20は広告なしの無料ロジックパズルです。すべての追加モードが解放されています。',
    ar: '4=20 لعبة منطق مجانية بدون إعلانات. جميع الأوضاع الإضافية مفتوحة بالكامل.',
  );

  String get modesFooter => _t(
    en: 'Pick any mode and play at your own pace — no timer, no pressure.',
    fr: 'Choisissez un mode pour jouer à votre rythme — aucune limite, aucun chrono.',
    es: 'Elige cualquier modo y juega a tu ritmo — sin temporizador ni presión.',
    de: 'Wähle einen Modus und spiele in deinem Tempo — ohne Zeitdruck.',
    pt: 'Escolha qualquer modo e jogue no seu ritmo — sem cronômetro, sem pressão.',
    it: 'Scegli una modalità e gioca al tuo ritmo — senza timer né pressione.',
    ja: '好きなモードを選んで自分のペースでプレイできます。制限時間はありません。',
    ar: 'اختر أي وضع والعب على مهلك — بلا مؤقت وبلا ضغط.',
  );

  String get difficulty => _t(
    en: 'Difficulty',
    fr: 'Difficulté',
    es: 'Dificultad',
    de: 'Schwierigkeit',
    pt: 'Dificuldade',
    it: 'Difficoltà',
    ja: '難易度',
    ar: 'الصعوبة',
  );

  String played(int done, int total) => _t(
    en: 'Played $done/$total',
    fr: 'Joués $done/$total',
    es: 'Jugados $done/$total',
    de: 'Gespielt $done/$total',
    pt: 'Jogados $done/$total',
    it: 'Giocati $done/$total',
    ja: 'クリア $done/$total',
    ar: 'المكتمل $done/$total',
  );

  String levelLabel(int level, int total) => '$level / $total';

  String levelShort(int level) => _t(
    en: 'Level: $level',
    fr: 'Niveau : $level',
    es: 'Nivel: $level',
    de: 'Level: $level',
    pt: 'Nível: $level',
    it: 'Livello: $level',
    ja: 'レベル: $level',
    ar: 'المستوى: $level',
  );

  String numbersLine(String raw, String sorted) => _t(
    en: 'Number: $raw ($sorted)',
    fr: 'Chiffres : $raw ($sorted)',
    es: 'Números: $raw ($sorted)',
    de: 'Zahlen: $raw ($sorted)',
    pt: 'Números: $raw ($sorted)',
    it: 'Numeri: $raw ($sorted)',
    ja: '数字: $raw ($sorted)',
    ar: 'الأرقام: $raw ($sorted)',
  );

  String lastSolutionLine(String expr) => _t(
    en: 'Your last solution: $expr',
    fr: 'Dernière solution : $expr',
    es: 'Última solución: $expr',
    de: 'Letzte Lösung: $expr',
    pt: 'Última solução: $expr',
    it: 'Ultima soluzione: $expr',
    ja: '前回の解答: $expr',
    ar: 'آخر حل: $expr',
  );

  String solutionsSeenCount(int count) => _t(
    en: 'You have seen a solution $count times',
    fr: 'Solutions consultées : $count',
    es: 'Soluciones vistas: $count',
    de: 'Angesehene Lösungen: $count',
    pt: 'Soluções vistas: $count',
    it: 'Soluzioni viste: $count',
    ja: '解答を見た回数: $count回',
    ar: 'عدد الحلول المعروضة: $count',
  );

  String get mainModeBadge => _t(
    en: 'MAIN MODE',
    fr: 'MODE PRINCIPAL',
    es: 'MODO PRINCIPAL',
    de: 'HAUPTMODUS',
    pt: 'MODO PRINCIPAL',
    it: 'MODO PRINCIPALE',
    ja: 'メイン',
    ar: 'الوضع الرئيسي',
  );

  String get extraModesTitle => _t(
    en: '4≠20 Modes',
    fr: 'Modes 4≠20',
    es: 'Modos 4≠20',
    de: '4≠20 Modi',
    pt: 'Modos 4≠20',
    it: 'Modalità 4≠20',
    ja: '4≠20 モード',
    ar: 'أوضاع 4≠20',
  );

  String get selectLevel => _t(
    en: 'Levels',
    fr: 'Niveaux',
    es: 'Niveles',
    de: 'Level',
    pt: 'Níveis',
    it: 'Livelli',
    ja: 'レベル',
    ar: 'المستويات',
  );

  String get settings => _t(
    en: 'Settings',
    fr: 'Paramètres',
    es: 'Ajustes',
    de: 'Einstellungen',
    pt: 'Configurações',
    it: 'Impostazioni',
    ja: '設定',
    ar: 'الإعدادات',
  );

  String get howToPlay => _t(
    en: 'How to play',
    fr: 'Comment jouer',
    es: 'Cómo jugar',
    de: 'Spielanleitung',
    pt: 'Como jogar',
    it: 'Come giocare',
    ja: '遊び方',
    ar: 'طريقة اللعب',
  );

  String get resetLevel => _t(
    en: 'Reset',
    fr: 'Effacer',
    es: 'Reiniciar',
    de: 'Zurücksetzen',
    pt: 'Limpar',
    it: 'Ripristina',
    ja: 'リセット',
    ar: 'إعادة',
  );

  String get hint => _t(
    en: 'Help',
    fr: 'Aide',
    es: 'Ayuda',
    de: 'Hilfe',
    pt: 'Ajuda',
    it: 'Aiuto',
    ja: 'ヘルプ',
    ar: 'مساعدة',
  );

  String get solutionTitle => _t(
    en: 'Solution:',
    fr: 'Solution :',
    es: 'Solución:',
    de: 'Lösung:',
    pt: 'Solução:',
    it: 'Soluzione:',
    ja: '解答:',
    ar: 'الحل:',
  );

  String get nextLevel => _t(
    en: 'Next level',
    fr: 'Niveau suivant',
    es: 'Siguiente nivel',
    de: 'Nächstes Level',
    pt: 'Próximo nível',
    it: 'Prossimo livello',
    ja: '次のレベル',
    ar: 'المستوى التالي',
  );

  String get skipLevel => _t(
    en: 'Skip level →',
    fr: 'Passer ce niveau →',
    es: 'Saltar nivel →',
    de: 'Level überspringen →',
    pt: 'Pular nível →',
    it: 'Salta livello →',
    ja: 'スキップ →',
    ar: 'تخطي المستوى ←',
  );

  String get tapHintOnboarding => _t(
    en: 'Drag symbols between numbers (or tap)',
    fr: 'Glissez les symboles entre les chiffres (ou touchez)',
    es: 'Arrastra los símbolos entre los números (o toca)',
    de: 'Ziehe Symbole zwischen die Zahlen (oder tippe)',
    pt: 'Arraste os símbolos entre os números (ou toque)',
    it: 'Trascina i simboli tra i numeri (o tocca)',
    ja: '記号を数字の間にドラッグ（またはタップ）',
    ar: 'اسحب الرموز بين الأرقام (أو انقر عليها)',
  );

  String get pickOpenParenTip => _t(
    en: 'Tap or drag ( before a number',
    fr: 'Touchez ou glissez ( avant un chiffre',
    es: 'Toca o arrastra ( antes de un número',
    de: 'Tippe oder ziehe ( vor eine Zahl',
    pt: 'Toque ou arraste ( antes de um número',
    it: 'Tocca o trascina ( prima di un numero',
    ja: '数字の前に ( をタップまたはドラッグ',
    ar: 'انقر أو اسحب ( قبل أحد الأرقام',
  );

  String get pickCloseParenTip => _t(
    en: 'Tap or drag ) after a number',
    fr: 'Touchez ou glissez ) après un chiffre',
    es: 'Toca o arrastra ) después de un número',
    de: 'Tippe oder ziehe ) nach einer Zahl',
    pt: 'Toque ou arraste ) depois de um número',
    it: 'Tocca o trascina ) dopo un numero',
    ja: '数字の後に ) をタップまたはドラッグ',
    ar: 'انقر أو اسحب ) بعد أحد الأرقام',
  );

  // Daily 1-solution-per-day limit messages (faithful to 4=10!)
  String get dailyLimitQuestion => _t(
    en: 'Are you sure you need it?\nYou can only have one per day!',
    fr: 'Êtes-vous sûr d’en avoir besoin ?\nUne seule solution est disponible par jour !',
    es: '¿Seguro que la necesitas?\n¡Solo puedes ver una solución al día!',
    de: 'Bist du sicher?\nDu kannst nur eine Lösung pro Tag ansehen!',
    pt: 'Tem certeza de que precisa?\nVocê só pode ver uma solução por dia!',
    it: 'Sei sicuro di volerla vedere?\nPuoi vedere solo una soluzione al giorno!',
    ja: '本当に解答を見ますか？\n1日に1回だけ確認できます！',
    ar: 'هل أنت متأكد أنك تحتاجها؟\nيمكنك عرض حل واحد فقط في اليوم!',
  );

  String get dailyLimitReachedTitle => _t(
    en: 'Daily solution already used today.',
    fr: 'Solution quotidienne déjà utilisée aujourd’hui.',
    es: 'Ya usaste tu solución diaria hoy.',
    de: 'Tägliche Lösung heute bereits genutzt.',
    pt: 'Você já usou sua solução diária hoje.',
    it: 'Hai già usato la soluzione giornaliera oggi.',
    ja: '本日の解答はすでに使用済みです。',
    ar: 'لقد استخدمت الحل اليومي بالفعل اليوم.',
  );

  String dailyLimitCountdown(int hours, int minutes) => _t(
    en: 'Next solution available in ${hours}h ${minutes}m',
    fr: 'Prochaine solution disponible dans ${hours}h ${minutes}m',
    es: 'Próxima solución disponible en ${hours}h ${minutes}m',
    de: 'Nächste Lösung verfügbar in $hours Std. $minutes Min.',
    pt: 'Próxima solução disponível em ${hours}h ${minutes}m',
    it: 'Prossima soluzione disponibile tra ${hours}h ${minutes}m',
    ja: '次の解答まで あと $hours時間$minutes分',
    ar: 'الحل التالي متاح خلال $hoursس $minutesد',
  );

  String get dailyLimitTomorrowBtn => _t(
    en: 'Come back tomorrow',
    fr: 'Revenez demain',
    es: 'Vuelve mañana',
    de: 'Morgen wieder verfügbar',
    pt: 'Volte amanhã',
    it: 'Torna domani',
    ja: 'また明日',
    ar: 'عد غداً',
  );

  String get hintRevealBtn => _t(
    en: 'Show me',
    fr: 'Montrer',
    es: 'Mostrar',
    de: 'Zeigen',
    pt: 'Mostrar',
    it: 'Mostra',
    ja: '解答を見る',
    ar: 'أظهر الحل',
  );

  String get hintApplyBtn => _t(
    en: 'Apply',
    fr: 'Appliquer',
    es: 'Aplicar',
    de: 'Anwenden',
    pt: 'Aplicar',
    it: 'Applica',
    ja: '適用',
    ar: 'تطبيق',
  );

  String get close => _t(
    en: 'Close',
    fr: 'Fermer',
    es: 'Cerrar',
    de: 'Schließen',
    pt: 'Fechar',
    it: 'Chiudi',
    ja: '閉じる',
    ar: 'إغلاق',
  );

  String get cancel => _t(
    en: 'Cancel',
    fr: 'Annuler',
    es: 'Cancelar',
    de: 'Abbrechen',
    pt: 'Cancelar',
    it: 'Annulla',
    ja: 'キャンセル',
    ar: 'إلغاء',
  );

  String get divisionByZero => _t(
    en: 'Division by 0',
    fr: 'Division par 0',
    es: 'División por 0',
    de: 'Division durch 0',
    pt: 'Divisão por 0',
    it: 'Divisione per 0',
    ja: '0で割ることはできません',
    ar: 'القسمة على 0',
  );

  String get openParenIncomplete => _t(
    en: 'Place the matching bracket',
    fr: 'Placez la parenthèse manquante',
    es: 'Coloca el paréntesis que falta',
    de: 'Setze die passende Klammer',
    pt: 'Coloque o parêntese correspondente',
    it: 'Inserisci la parentesi mancante',
    ja: '対になる括弧を置いてください',
    ar: 'ضع القوس المقابل',
  );

  // Audio & Visual Settings
  String get musicAmbient => _t(
    en: 'Calm ambient music',
    fr: 'Musique paisible',
    es: 'Música ambiental tranquila',
    de: 'Ruhige Hintergrundmusik',
    pt: 'Música ambiente calma',
    it: 'Musica ambientale calma',
    ja: '穏やかなBGM',
    ar: 'موسيقى هادئة',
  );

  String get musicAmbientDesc => _t(
    en: 'Gentle relaxing background soundtrack',
    fr: 'Fond sonore doux et relaxant (désactivable)',
    es: 'Sonido de fondo suave y relajante',
    de: 'Sanfte, entspannende Hintergrundmusik',
    pt: 'Trilha sonora suave e relaxante',
    it: 'Sottofondo musicale rilassante',
    ja: 'リラックスできる環境音（オン/オフ可能）',
    ar: 'خلفية موسيقية هادئة ومريحة',
  );

  String get soundEffects => _t(
    en: 'Piece & button sounds',
    fr: 'Sons des pièces & boutons',
    es: 'Sonidos de piezas y botones',
    de: 'Tasten- & Spielgeräusche',
    pt: 'Sons das peças e botões',
    it: 'Suoni di pezzi e pulsanti',
    ja: '効果音（操作・クリア）',
    ar: 'أصوات الأزرار والقطع',
  );

  String get soundEffectsDesc => _t(
    en: 'Tactile piece clicks and victory chime',
    fr: 'Sons tactiles des pièces et mélodie de réussite',
    es: 'Sonidos táctiles y melodía de victoria',
    de: 'Sanfte Klicks und Siegesmelodie',
    pt: 'Cliques táteis e melodia de vitória',
    it: 'Suoni tattili e melodia di vittoria',
    ja: '心地よい操作音とクリアチャイム',
    ar: 'أصوات لمسية ناعمة ونغمة الفوز',
  );

  String get backgroundStyle => _t(
    en: 'Background',
    fr: 'Fond d’écran',
    es: 'Fondo',
    de: 'Hintergrund',
    pt: 'Plano de fundo',
    it: 'Sfondo',
    ja: '背景テーマ',
    ar: 'الخلفية',
  );

  List<String> get sceneNames => _t(
    en: const ['Varied', 'Mountains', 'Dunes', 'Ocean', 'Forest', 'Hills'],
    fr: const ['Varié', 'Montagnes', 'Dunes', 'Océan', 'Forêt', 'Collines'],
    es: const ['Variado', 'Montañas', 'Dunas', 'Océano', 'Bosque', 'Colinas'],
    de: const ['Abwechselnd', 'Berge', 'Dünen', 'Ozean', 'Wald', 'Hügel'],
    pt: const ['Variado', 'Montanhas', 'Dunas', 'Oceano', 'Floresta', 'Colinas'],
    it: const ['Vario', 'Montagne', 'Dune', 'Oceano', 'Foresta', 'Colline'],
    ja: const ['自動', '山並み', '砂丘', '海と月', '森', '丘'],
    ar: const ['متنوع', 'جبال', 'كثبان', 'محيط', 'غابة', 'تلال'],
  );

  String get themeDark => _t(
    en: 'Dark theme (Night)',
    fr: 'Thème sombre (Nuit)',
    es: 'Tema oscuro (Noche)',
    de: 'Dunkles Design (Nacht)',
    pt: 'Tema escuro (Noite)',
    it: 'Tema scuro (Notte)',
    ja: 'ダークテーマ（夜）',
    ar: 'المظهر الداكن (ليلي)',
  );

  String get themeLight => _t(
    en: 'Light theme (Paper)',
    fr: 'Thème clair (Papier)',
    es: 'Tema claro (Papel)',
    de: 'Helles Design (Papier)',
    pt: 'Tema claro (Papel)',
    it: 'Tema chiaro (Carta)',
    ja: 'ライトテーマ（紙）',
    ar: 'المظهر الفاتح (ورقي)',
  );

  String get showLiveValue => _t(
    en: 'Show live result',
    fr: 'Afficher le résultat actuel',
    es: 'Mostrar resultado actual',
    de: 'Aktuelles Ergebnis anzeigen',
    pt: 'Mostrar resultado atual',
    it: 'Mostra risultato attuale',
    ja: '現在の計算結果を表示',
    ar: 'عرض النتيجة الحالية',
  );

  String get showLiveValueDesc => _t(
    en: 'Shows the evaluated value once all 3 operators are placed',
    fr: 'Affiche la valeur calculée lorsque les 3 symboles sont posés',
    es: 'Muestra el valor calculado al colocar los 3 operadores',
    de: 'Zeigt den berechneten Wert, sobald alle 3 Operatoren gesetzt sind',
    pt: 'Mostra o valor calculado quando os 3 operadores são colocados',
    it: 'Mostra il valore calcolato una volta posizionati i 3 operatori',
    ja: '3つの記号を置くと計算結果を表示します',
    ar: 'يعرض القيمة المحسوبة عند وضع جميع العمليات الثلاث',
  );

  String get haptics => _t(
    en: 'Soft haptics',
    fr: 'Vibrations douces',
    es: 'Vibración suave',
    de: 'Sanfte Haptik',
    pt: 'Vibração suave',
    it: 'Vibrazione leggera',
    ja: '触覚フィードバック',
    ar: 'اهتزاز خفيف',
  );

  String get language => _t(
    en: 'Language',
    fr: 'Langue',
    es: 'Idioma',
    de: 'Sprache',
    pt: 'Idioma',
    it: 'Lingua',
    ja: '言語',
    ar: 'اللغة',
  );

  String get resetModeProgress => _t(
    en: 'Reset current mode',
    fr: 'Réinitialiser ce mode',
    es: 'Reiniciar este modo',
    de: 'Modus zurücksetzen',
    pt: 'Redefinir este modo',
    it: 'Ripristina modalità',
    ja: 'このモードを初期化',
    ar: 'إعادة تعيين الوضع',
  );

  String get resetConfirmTitle => _t(
    en: 'Reset progress?',
    fr: 'Réinitialiser la progression ?',
    es: '¿Reiniciar el progreso?',
    de: 'Fortschritt zurücksetzen?',
    pt: 'Redefinir progresso?',
    it: 'Ripristinare i progressi?',
    ja: '進捗をリセットしますか？',
    ar: 'إعادة تعيين التقدم؟',
  );

  String resetConfirmBody(String modeTitle) => _t(
    en: 'Clear all completed levels for mode $modeTitle?',
    fr: 'Voulez-vous effacer votre progression pour le mode $modeTitle ?',
    es: '¿Borrar todos los niveles completados del modo $modeTitle?',
    de: 'Alle abgeschlossenen Level im Modus $modeTitle löschen?',
    pt: 'Apagar todos os níveis concluídos do modo $modeTitle?',
    it: 'Cancellare tutti i livelli completati nella modalità $modeTitle?',
    ja: 'モード $modeTitle のクリア履歴をすべて消去しますか？',
    ar: 'هل تريد مسح جميع المستويات المكتملة لوضع $modeTitle؟',
  );

  String get reset => _t(
    en: 'Reset',
    fr: 'Réinitialiser',
    es: 'Reiniciar',
    de: 'Zurücksetzen',
    pt: 'Redefinir',
    it: 'Ripristina',
    ja: 'リセット',
    ar: 'إعادة تعيين',
  );

  // Cross-device Encrypted File-Only Backup & Restore (.420sav)
  String get backupTitle => _t(
    en: 'Backup & Transfer',
    fr: 'Sauvegarde & Transfert',
    es: 'Copia y Transferencia',
    de: 'Sicherung & Übertragung',
    pt: 'Backup e Transferência',
    it: 'Backup e Trasferimento',
    ja: 'バックアップと移行',
    ar: 'النسخ الاحتياطي والنقل',
  );

  String get backupSubtitle => _t(
    en: 'Export or import a tamper-protected binary .420sav file to move your progress to another phone.',
    fr: 'Exportez ou importez un fichier binaire protégé .420sav pour transférer votre progression sur un autre téléphone.',
    es: 'Exporta o importa un archivo binario protegido .420sav para transferir tu progreso a otro teléfono.',
    de: 'Exportiere oder importiere eine geschützte .420sav-Binärdatei für dein anderes Smartphone.',
    pt: 'Exporte ou importe um arquivo binário protegido .420sav para transferir seu progresso para outro celular.',
    it: 'Esporta o importa un file binario protetto .420sav per trasferire i progressi su un altro telefono.',
    ja: '改ざん防止された暗号化バイナリ .420sav ファイルで別の端末へ進捗を移行できます。',
    ar: 'صدّر أو استورد ملف .420sav ثنائي مشفر ومحمٍ من التعديل لنقل تقدمك إلى هاتف آخر.',
  );

  String backupProgressSummary(int done, int total) => _t(
    en: 'Current progress: $done / $total levels solved',
    fr: 'Progression actuelle : $done / $total niveaux résolus',
    es: 'Progreso actual: $done / $total niveles resueltos',
    de: 'Aktueller Fortschritt: $done / $total Level gelöst',
    pt: 'Progresso atual: $done / $total níveis resolvidos',
    it: 'Progresso attuale: $done / $total livelli risolti',
    ja: '現在の進捗: $done / $total レベルクリア',
    ar: 'التقدم الحالي: $done / $total مستوى مكتمل',
  );

  String get backupSecurityBadge => _t(
    en: 'Encrypted & cryptographically signed binary (.420sav) — edited files are rejected.',
    fr: 'Fichier binaire chiffré et signé (.420sav) — tout fichier modifié est rejeté.',
    es: 'Archivo binario cifrado y firmado (.420sav) — los archivos modificados se rechazan.',
    de: 'Verschlüsselte & signierte Binärdatei (.420sav) — manipulierte Dateien werden abgelehnt.',
    pt: 'Arquivo binário criptografado e assinado (.420sav) — arquivos editados são rejeitados.',
    it: 'File binario crittografato e firmato (.420sav) — i file modificati vengono rifiutati.',
    ja: '暗号化・署名済みバイナリ（.420sav）— 改ざんされたファイルは拒否されます。',
    ar: 'ملف ثنائي مشفّر وموقّع رقمياً (.420sav) — يتم رفض أي ملف معدّل.',
  );

  String get backupExportHeading => _t(
    en: 'Export backup file',
    fr: 'Exporter le fichier de sauvegarde',
    es: 'Exportar archivo de copia',
    de: 'Sicherungsdatei exportieren',
    pt: 'Exportar arquivo de backup',
    it: 'Esporta file di backup',
    ja: 'バックアップファイルを書き出す',
    ar: 'تصدير ملف النسخة الاحتياطية',
  );

  String get backupImportHeading => _t(
    en: 'Restore on this phone',
    fr: 'Restaurer sur ce téléphone',
    es: 'Restaurar en este teléfono',
    de: 'Auf diesem Gerät wiederherstellen',
    pt: 'Restaurar neste celular',
    it: 'Ripristina su questo telefono',
    ja: 'この端末に復元',
    ar: 'الاستعادة على هذا الهاتف',
  );

  String get backupSaveFile => _t(
    en: 'Save .420sav',
    fr: 'Enregistrer .420sav',
    es: 'Guardar .420sav',
    de: '.420sav speichern',
    pt: 'Salvar .420sav',
    it: 'Salva .420sav',
    ja: '.420sav を保存',
    ar: 'حفظ .420sav',
  );

  String get backupShareFile => _t(
    en: 'Share .420sav',
    fr: 'Partager .420sav',
    es: 'Compartir .420sav',
    de: '.420sav teilen',
    pt: 'Compartilhar .420sav',
    it: 'Condividi .420sav',
    ja: '.420sav を共有',
    ar: 'مشاركة .420sav',
  );

  String get backupOpenFile => _t(
    en: 'Import .420sav backup file',
    fr: 'Importer un fichier .420sav',
    es: 'Importar archivo .420sav',
    de: '.420sav-Datei importieren',
    pt: 'Importar arquivo .420sav',
    it: 'Importa file .420sav',
    ja: '.420sav ファイルを読み込む',
    ar: 'استيراد ملف .420sav',
  );

  String get backupMergeToggle => _t(
    en: 'Merge with local progress',
    fr: 'Fusionner avec la progression locale',
    es: 'Combinar con el progreso local',
    de: 'Mit lokalem Fortschritt zusammenführen',
    pt: 'Mesclar com o progresso local',
    it: 'Unisci con i progressi locali',
    ja: '現在の進捗と統合する',
    ar: 'دمج مع التقدم المحلي',
  );

  String get backupSavedFileMsg => _t(
    en: 'Encrypted .420sav backup saved successfully!',
    fr: 'Sauvegarde chiffrée .420sav enregistrée avec succès !',
    es: '¡Copia cifrada .420sav guardada con éxito!',
    de: 'Verschlüsselte .420sav-Sicherung gespeichert!',
    pt: 'Backup criptografado .420sav salvo com sucesso!',
    it: 'Backup crittografato .420sav salvato con successo!',
    ja: '暗号化バックアップ（.420sav）を保存しました！',
    ar: 'تم حفظ النسخة المشفرة .420sav بنجاح!',
  );

  String get backupSharedFileMsg => _t(
    en: 'Share sheet opened for your encrypted .420sav file.',
    fr: 'Partage du fichier chiffré .420sav ouvert.',
    es: 'Menú para compartir el archivo .420sav abierto.',
    de: 'Teilen-Menü für die .420sav-Datei geöffnet.',
    pt: 'Menu de compartilhamento do arquivo .420sav aberto.',
    it: 'Condivisione del file .420sav aperta.',
    ja: '.420sav ファイルの共有メニューを開きました。',
    ar: 'تم فتح نافذة مشاركة ملف .420sav المشفر.',
  );

  String backupRestoredMsg(int count) => _t(
    en: 'Verified backup restored! ($count solved levels synced)',
    fr: 'Sauvegarde authentifiée restaurée ! ($count niveaux enregistrés)',
    es: '¡Copia verificada restaurada! ($count niveles sincronizados)',
    de: 'Geprüfte Sicherung wiederhergestellt! ($count gelöste Level)',
    pt: 'Backup verificado restaurado! ($count níveis sincronizados)',
    it: 'Backup verificato ripristinato! ($count livelli sincronizzati)',
    ja: '署名検証済みの進捗を復元しました！（$count レベル）',
    ar: 'تمت استعادة النسخة الموثّقة! ($count مستوى محفوظ)',
  );

  String get backupInvalidMsg => _t(
    en: 'Invalid or tampered backup file. Only unmodified .420sav files are accepted.',
    fr: 'Fichier invalide ou modifié. Seuls les fichiers .420sav authentiques sont acceptés.',
    es: 'Archivo no válido o alterado. Solo se aceptan archivos .420sav auténticos.',
    de: 'Ungültige oder manipulierte Datei. Nur unveränderte .420sav-Dateien werden akzeptiert.',
    pt: 'Arquivo inválido ou alterado. Apenas arquivos .420sav autênticos são aceitos.',
    it: 'File non valido o alterato. Sono accettati solo file .420sav autentici.',
    ja: '無効または改ざんされたファイルです。正規の .420sav ファイルのみ復元できます。',
    ar: 'ملف غير صالح أو تم تعديله. تُقبل فقط ملفات .420sav الأصلية.',
  );

  String get backupAutoNote => _t(
    en: 'Android Google Auto Backup is also enabled automatically.',
    fr: 'La sauvegarde automatique Google Android est également activée.',
    es: 'La copia automática de Google Android también está activada.',
    de: 'Android Google Auto Backup ist ebenfalls automatisch aktiviert.',
    pt: 'O Backup Automático do Google Android também está ativado.',
    it: 'Anche il backup automatico di Google Android è attivo.',
    ja: 'Android の Google 自動バックアップにも対応しています。',
    ar: 'النسخ الاحتياطي التلقائي من Google Android مفعّل أيضاً.',
  );

  // Rules modal
  String ruleObjective(int target) => _t(
    en: 'Use the 4 given numbers and available symbols to reach $target.',
    fr: 'Utilisez les 4 chiffres donnés et les symboles disponibles pour obtenir $target.',
    es: 'Usa los 4 números dados y los símbolos disponibles para obtener $target.',
    de: 'Verwende die 4 Zahlen und die verfügbaren Symbole, um $target zu erreichen.',
    pt: 'Use os 4 números dados e os símbolos disponíveis para chegar a $target.',
    it: 'Usa i 4 numeri dati e i simboli disponibili per ottenere $target.',
    ja: '与えられた4つの数字と記号を組み合わせて $target を作ります。',
    ar: 'استخدم الأرقام الأربعة والرموز المتاحة للوصول إلى $target.',
  );

  String get ruleOrder => _t(
    en: 'Freely drag numbers to reorder them, or tap two numbers to swap.',
    fr: 'Glissez librement les chiffres pour les réorganiser, ou touchez deux chiffres pour les échanger.',
    es: 'Arrastra los números para reordenarlos o toca dos números para intercambiarlos.',
    de: 'Ziehe Zahlen zum Umsortieren oder tippe zwei Zahlen zum Tauschen an.',
    pt: 'Arraste os números para reordenar ou toque em dois números para trocar.',
    it: 'Trascina i numeri per riordinarli o tocca due numeri per scambiarli.',
    ja: '数字はドラッグまたは2つタップして自由に並べ替えられます。',
    ar: 'اسحب الأرقام لإعادة ترتيبها بحرية، أو انقر على رقمين لتبديلهما.',
  );

  String get ruleOps => _t(
    en: 'Freely drag +, −, ×, ÷ between numbers (or tap). Drag a placed symbol off to remove it.',
    fr: 'Glissez +, −, ×, ÷ entre les chiffres (ou touchez). Glissez un symbole posé hors de la ligne pour le retirer.',
    es: 'Arrastra +, −, ×, ÷ entre los números (o toca). Arrastra fuera un símbolo para quitarlo.',
    de: 'Ziehe +, −, ×, ÷ zwischen die Zahlen (oder tippe). Ziehe ein Symbol weg, um es zu entfernen.',
    pt: 'Arraste +, −, ×, ÷ entre os números (ou toque). Arraste um símbolo para fora para removê-lo.',
    it: 'Trascina +, −, ×, ÷ tra i numeri (o tocca). Trascina fuori un simbolo per rimuoverlo.',
    ja: '+, −, ×, ÷ を数字の間にドラッグまたはタップ。外へドラッグで削除できます。',
    ar: 'اسحب +، −، ×، ÷ بين الأرقام (أو انقر). اسحب الرمز للخارج لإزالته.',
  );

  String get ruleParens => _t(
    en: 'Drag ( and ) separately to group 2 or 3 adjacent numbers. Standard order of operations applies.',
    fr: 'Glissez ( et ) séparément pour encadrer 2 ou 3 chiffres consécutifs. La priorité standard s’applique.',
    es: 'Arrastra ( y ) por separado para agrupar 2 o 3 números. Se aplica el orden estándar de operaciones.',
    de: 'Ziehe ( und ) einzeln um 2 oder 3 Zahlen. Es gilt Punkt-vor-Strich-Rechnung.',
    pt: 'Arraste ( e ) separadamente para agrupar 2 ou 3 números. A ordem padrão das operações se aplica.',
    it: 'Trascina ( e ) separatamente per raggruppare 2 o 3 numeri. Vale l’ordine standard delle operazioni.',
    ja: '( と ) を別々に配置して2〜3個の数字を囲めます。四則演算の優先順位に従います。',
    ar: 'اسحب ( و ) بشكل مستقل لتجميع رقمين أو ثلاثة. تُطبّق أولوية العمليات الحسابية.',
  );

  String get ruleRestricted => _t(
    en: 'Some levels disable one or more symbols for an extra logic twist.',
    fr: 'Certains niveaux désactivent un ou plusieurs symboles pour enrichir le défi.',
    es: 'Algunos niveles desactivan uno o más símbolos para añadir dificultad.',
    de: 'Einige Level deaktivieren bestimmte Symbole als zusätzliche Herausforderung.',
    pt: 'Alguns níveis desativam um ou mais símbolos para aumentar o desafio.',
    it: 'Alcuni livelli disattivano uno o più simboli per una sfida in più.',
    ja: '一部のレベルでは使える記号が制限されます。',
    ar: 'بعض المستويات تعطل رمزاً أو أكثر لزيادة التحدي.',
  );

  String get randomModeTitle => _t(
    en: 'Endless practice',
    fr: 'Entraînement libre',
    es: 'Práctica infinita',
    de: 'Endlos-Training',
    pt: 'Prática livre',
    it: 'Pratica libera',
    ja: 'エンドレス練習',
    ar: 'تدريب لا نهائي',
  );

  String get newRandomPuzzle => _t(
    en: 'New puzzle',
    fr: 'Nouveau puzzle',
    es: 'Nuevo puzle',
    de: 'Neues Rätsel',
    pt: 'Novo desafio',
    it: 'Nuovo puzzle',
    ja: '次の問題',
    ar: 'لغز جديد',
  );

  String get solvedCount => _t(
    en: 'Solved',
    fr: 'Résolus',
    es: 'Resueltos',
    de: 'Gelöst',
    pt: 'Resolvidos',
    it: 'Risolti',
    ja: 'クリア',
    ar: 'المحلولة',
  );
}
