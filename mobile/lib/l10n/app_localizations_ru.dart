// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get appName => 'Anchor Notes';

  @override
  String get commonBack => 'Назад';

  @override
  String get commonCancel => 'Отмена';

  @override
  String get commonClose => 'Закрыть';

  @override
  String get commonDone => 'Готово';

  @override
  String get commonMenu => 'Меню';

  @override
  String get commonCloseMenu => 'Закрыть меню';

  @override
  String get commonShowPassword => 'Показать пароль';

  @override
  String get commonHidePassword => 'Скрыть пароль';

  @override
  String get commonSelectedNotes => 'Выбранные заметки';

  @override
  String get commonPlay => 'Воспроизвести';

  @override
  String get commonPause => 'Пауза';

  @override
  String commonPlayItem(String name) {
    return 'Воспроизвести $name';
  }

  @override
  String commonPauseItem(String name) {
    return 'Приостановить $name';
  }

  @override
  String commonSwitchOn(String label) {
    return '$label, включено';
  }

  @override
  String commonSwitchOff(String label) {
    return '$label, выключено';
  }

  @override
  String get formOffline =>
      'Нет подключения к интернету. Подключитесь, чтобы продолжить.';

  @override
  String get linkInvalid => 'Недопустимая ссылка';

  @override
  String get linkCantOpen => 'Не удалось открыть ссылку';

  @override
  String get densityDefault => 'По умолчанию';

  @override
  String get densityCompact => 'Компактная';

  @override
  String get noteFontSans => 'Без засечек';

  @override
  String get noteFontSerif => 'С засечками';

  @override
  String get noteFontMono => 'Моноширинный';

  @override
  String get textSizeSmall => 'Мелкий';

  @override
  String get textSizeDefault => 'По умолчанию';

  @override
  String get textSizeLarge => 'Крупный';

  @override
  String get lineSpacingTight => 'Плотный';

  @override
  String get lineSpacingRelaxed => 'Свободный';

  @override
  String get errorOffline => 'Нет подключения к интернету.';

  @override
  String get errorTimeout => 'Сервер слишком долго не отвечает.';

  @override
  String get errorCertificate => 'Сертификат сервера не является доверенным.';

  @override
  String get errorCancelled => 'Запрос отменён.';

  @override
  String get errorSignInAgain => 'Войдите снова, чтобы продолжить.';

  @override
  String get errorForbidden => 'У вас нет разрешения на это действие.';

  @override
  String get errorNotFound => 'Элемент не найден.';

  @override
  String get errorIncompatible =>
      'Приложение и сервер несовместимы. Обновите их, чтобы продолжить.';

  @override
  String get errorCheckInput => 'Проверьте введённые данные.';

  @override
  String get errorGeneric => 'Что-то пошло не так. Попробуйте снова.';

  @override
  String get errorServer =>
      'На сервере произошла ошибка. Повторите попытку позже.';

  @override
  String get commonSave => 'Сохранить';

  @override
  String get commonSaving => 'Сохранение…';

  @override
  String get commonUndo => 'Отменить';

  @override
  String get fieldName => 'Имя';

  @override
  String get fieldNameHint => 'Ваше имя';

  @override
  String get fieldEmail => 'Электронная почта';

  @override
  String get fieldEmailHint => 'you@example.com';

  @override
  String get fieldPassword => 'Пароль';

  @override
  String get fieldCurrentPassword => 'Текущий пароль';

  @override
  String get fieldNewPassword => 'Новый пароль';

  @override
  String passwordHelp(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Не менее $count символов.',
      many: 'Не менее $count символов.',
      few: 'Не менее $count символов.',
      one: 'Не менее $count символа.',
    );
    return '$_temp0';
  }

  @override
  String get authEnterName => 'Введите имя.';

  @override
  String get authEnterEmail => 'Введите адрес электронной почты.';

  @override
  String get authEnterValidEmail =>
      'Введите корректный адрес электронной почты.';

  @override
  String get authEnterPassword => 'Введите пароль.';

  @override
  String get authEnterCurrentPassword => 'Введите текущий пароль.';

  @override
  String authPasswordTooShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Используйте не менее $count символов.',
      many: 'Используйте не менее $count символов.',
      few: 'Используйте не менее $count символов.',
      one: 'Используйте не менее $count символа.',
    );
    return '$_temp0';
  }

  @override
  String get fieldTwoStepCode => 'Код из приложения-аутентификатора';

  @override
  String get authTwoStepCodeHelp =>
      'Потеряли телефон? Введите вместо этого один из резервных кодов.';

  @override
  String get authProviderCodeTitle => 'Ещё один шаг';

  @override
  String authProviderCodeSubtitle(String provider) {
    return 'Вход через $provider выполнен. Чтобы завершить, введите код из приложения-аутентификатора.';
  }

  @override
  String get authEnterTwoStepCode =>
      'Введите код из приложения-аутентификатора.';

  @override
  String get authWrongTwoStepCode =>
      'Неверный код. Проверьте приложение-аутентификатор и повторите попытку.';

  @override
  String get authPasskeyOnly =>
      'Вход в этот аккаунт: по ключу доступа. Войдите в веб-версии и отсканируйте QR-код из «Настройки › Вход с телефона».';

  @override
  String get authSecondFactorSetup =>
      'Администратор требует, чтобы все входили с ключом доступа или приложением-аутентификатором. Настройте его в веб-версии Anchor+, а затем войдите здесь.';

  @override
  String get authIncorrectCredentials =>
      'Неверный адрес электронной почты или пароль.';

  @override
  String get authPasswordless =>
      'Для этой учётной записи пароль не используется. Войдите через внешний сервис.';

  @override
  String get authPendingApproval =>
      'Ваша учётная запись ожидает одобрения администратора.';

  @override
  String authPasswordSignInOff(String provider) {
    return 'Вход по электронной почте и паролю отключён. Войдите через $provider.';
  }

  @override
  String authPasswordSignUpOff(String provider) {
    return 'Регистрация по электронной почте и паролю отключена. Зарегистрируйтесь через $provider.';
  }

  @override
  String get authPasswordSignInOffHere =>
      'На этом сервере вход по электронной почте и паролю отключён.';

  @override
  String get authPasswordSignUpOffHere =>
      'На этом сервере регистрация по электронной почте и паролю отключена.';

  @override
  String get authRegistrationClosed =>
      'Этот сервер не принимает новые учётные записи.';

  @override
  String get authEmailTaken => 'Учётная запись с таким адресом уже существует.';

  @override
  String get authWrongCurrentPassword => 'Неверный текущий пароль.';

  @override
  String get authSamePassword => 'Новый пароль должен отличаться от текущего.';

  @override
  String get authUnreachable =>
      'Не удалось связаться с сервером. Проверьте подключение и повторите попытку.';

  @override
  String get authProviderNotSetUp =>
      'На этом сервере не настроен вход через внешний сервис.';

  @override
  String get authProviderFailed =>
      'Не удалось войти через внешний сервис. Повторите попытку.';

  @override
  String authProviderFailedWith(String detail) {
    return 'Не удалось войти через внешний сервис: $detail';
  }

  @override
  String get authSignIn => 'Войти';

  @override
  String get authSigningIn => 'Вход…';

  @override
  String authContinueWith(String provider) {
    return 'Продолжить через $provider';
  }

  @override
  String authOpeningProvider(String provider) {
    return 'Открывается $provider…';
  }

  @override
  String get authWelcomeBack => 'С возвращением';

  @override
  String get authSignInToAnchor =>
      'Войдите, чтобы продолжить работу с Anchor+.';

  @override
  String authSignInTo(String server) {
    return 'Войти на $server';
  }

  @override
  String get authOfflineSignIn =>
      'Нет подключения к интернету. Подключитесь, чтобы войти.';

  @override
  String get authNewToAnchor => 'Впервые в Anchor+?';

  @override
  String get authNoAccountNeeded => 'Нужны только заметки?';

  @override
  String get authUseWithoutServer => 'Использовать без сервера';

  @override
  String get authCreateAnAccount => 'Создать учётную запись';

  @override
  String get authOr => 'или';

  @override
  String get authCreateAccount => 'Создать учётную запись';

  @override
  String get authCreatingAccount => 'Создание учётной записи…';

  @override
  String get authCreateYourAccount => 'Создайте учётную запись';

  @override
  String get authApprovalNeeded =>
      'Перед входом новые учётные записи должны быть одобрены администратором.';

  @override
  String get authRegisterSubtitle => 'Начните записывать свои мысли.';

  @override
  String get authAlreadyHaveAccount => 'Уже есть учётная запись?';

  @override
  String authWelcomeName(String name) {
    return 'Добро пожаловать в Anchor+, $name';
  }

  @override
  String get authWaitingTitle => 'Ожидание одобрения';

  @override
  String get authWaitingMessage =>
      'Администратор должен одобрить вашу учётную запись, прежде чем вы сможете войти.';

  @override
  String get authBackToSignIn => 'Вернуться ко входу';

  @override
  String get passwordTitle => 'Пароль';

  @override
  String get passwordChange => 'Изменить пароль';

  @override
  String get passwordChanging => 'Изменение…';

  @override
  String get passwordChanged => 'Пароль изменён';

  @override
  String get passwordOffline =>
      'Нет подключения к интернету. Подключитесь, чтобы изменить пароль.';

  @override
  String get profileTitle => 'Профиль';

  @override
  String get profileSaved => 'Профиль сохранён';

  @override
  String get profileOffline =>
      'Нет подключения к интернету. Подключитесь, чтобы изменить профиль.';

  @override
  String get profilePhoto => 'Фото профиля';

  @override
  String get profilePhotoVisible =>
      'Его увидят люди, с которыми вы делитесь заметками.';

  @override
  String get profileTakePhoto => 'Сделать фото';

  @override
  String get profileChoosePhoto => 'Выбрать фото';

  @override
  String get profileRemovePhoto => 'Удалить фото';

  @override
  String get profilePhotoUpdated => 'Фото обновлено';

  @override
  String get profilePhotoUpdateFailed => 'Не удалось обновить фото';

  @override
  String get profilePhotoRemoved => 'Фото удалено';

  @override
  String get profilePhotoRemoveFailed => 'Не удалось удалить фото';

  @override
  String get profileEmailAdminOnly =>
      'Изменить адрес электронной почты может только администратор.';

  @override
  String get profileChangePhoto => 'Изменить фото профиля';

  @override
  String get commonContinue => 'Продолжить';

  @override
  String commonExpandedItem(String label) {
    return '$label, развёрнуто';
  }

  @override
  String commonCollapsedItem(String label) {
    return '$label, свёрнуто';
  }

  @override
  String get serverTitle => 'Сервер';

  @override
  String get serverWelcome => 'Добро пожаловать в Anchor+';

  @override
  String get serverSubtitle =>
      'Введите адрес сервера, чтобы синхронизировать заметки.';

  @override
  String get serverAddress => 'Адрес сервера';

  @override
  String get serverAddressHint => 'notes.example.com';

  @override
  String get serverConnecting => 'Подключение…';

  @override
  String get serverAdvanced => 'Дополнительно';

  @override
  String get serverSelfSigned => 'Разрешить самоподписанные сертификаты';

  @override
  String get serverSelfSignedWarning =>
      'Используйте только с сервером, которым вы управляете. Anchor+ не может проверить его подлинность.';

  @override
  String get serverHeaders => 'Дополнительные заголовки';

  @override
  String get serverHeadersHelp =>
      'Для прокси перед вашим сервером, например Cloudflare Access. Отправляются только этому серверу. Вставьте строки «Имя: значение» в поле имени, чтобы заполнить несколько сразу.';

  @override
  String get serverHeaderNameHint => 'Имя';

  @override
  String get serverHeaderValueHint => 'Значение';

  @override
  String get serverHeaderNameLabel => 'Имя заголовка';

  @override
  String get serverHeaderValueLabel => 'Значение заголовка';

  @override
  String get serverShowHeaderValue => 'Показать значение';

  @override
  String get serverHideHeaderValue => 'Скрыть значение';

  @override
  String get serverAddHeader => 'Добавить заголовок';

  @override
  String get serverRemoveHeader => 'Удалить заголовок';

  @override
  String serverRemoveNamedHeader(String name) {
    return 'Удалить $name';
  }

  @override
  String get serverHeaderRemoved => 'Заголовок удалён';

  @override
  String serverHeaderLimit(int max) {
    return 'Не более $max заголовков.';
  }

  @override
  String get serverHeaderNeedsName => 'Введите имя.';

  @override
  String get serverHeaderNeedsValue => 'Введите значение.';

  @override
  String get serverHeaderBadName => 'Только буквы, цифры и - _ .';

  @override
  String get serverHeaderBadValue => 'Есть символы, недопустимые в заголовке.';

  @override
  String get serverHeaderReserved =>
      'Anchor+ устанавливает этот заголовок самостоятельно.';

  @override
  String get serverHeaderRepeated => 'Уже добавлен выше.';

  @override
  String get serverSelfHosted =>
      'Заметки с этого телефона переместятся в ваш аккаунт.';

  @override
  String get serverEnterAddress => 'Введите адрес сервера.';

  @override
  String get serverEnterValidAddress => 'Введите корректный адрес сервера.';

  @override
  String get serverConnectFailed =>
      'Не удалось подключиться к серверу. Повторите попытку.';

  @override
  String serverNotAnchor(String host) {
    return '$host не является сервером Anchor. Проверьте адрес.';
  }

  @override
  String serverUntrusted(String host) {
    return 'Не удалось проверить сертификат $host. Если он самоподписанный, включите соответствующее разрешение в дополнительных настройках.';
  }

  @override
  String serverUnreachableNoScheme(String host) {
    return 'Не удалось связаться с $host. Проверьте адрес или добавьте http://, если сервер не использует https.';
  }

  @override
  String serverUnreachable(String host) {
    return 'Не удалось связаться с $host. Проверьте адрес и подключение.';
  }

  @override
  String get serverConnectAnyway => 'Всё равно подключиться';

  @override
  String serverLinkLabel(String host) {
    return 'Сервер $host. Изменить сервер';
  }

  @override
  String get commonMore => 'Ещё';

  @override
  String get commonCopy => 'Копировать';

  @override
  String get commonSelect => 'Выбрать';

  @override
  String get commonSelectAll => 'Выбрать всё';

  @override
  String get commonDeselectAll => 'Снять выделение';

  @override
  String get commonStopSelecting => 'Завершить выбор';

  @override
  String commonSelectedCount(int count) {
    return 'Выбрано: $count';
  }

  @override
  String get settingsTitle => 'Настройки';

  @override
  String settingsProfileCard(String name, String email) {
    return '$name, $email. Профиль';
  }

  @override
  String get settingsAppearance => 'Внешний вид';

  @override
  String get settingsLanguage => 'Язык';

  @override
  String get settingsLanguageSystem => 'Язык телефона';

  @override
  String get settingsDensity => 'Плотность';

  @override
  String get settingsDensityHelp =>
      'В компактном режиме на экране помещается больше заметок.';

  @override
  String get settingsAnimations => 'Анимации';

  @override
  String get settingsAnimationsHelp =>
      'В быстром режиме заметки, панели и меню открываются и закрываются вдвое быстрее.';

  @override
  String get animationsNormal => 'Обычные';

  @override
  String get animationsFast => 'Быстрые';

  @override
  String get settingsColorScheme => 'Цветовая схема';

  @override
  String get settingsMaterialYou => 'Material You';

  @override
  String get settingsMaterialYouHelp =>
      'Цвета ваших обоев, формы и волны Material. Заменяет цветовую схему.';

  @override
  String get colorSchemeAnchor => 'Anchor+';

  @override
  String get settingsCustomTheme => 'Своя тема';

  @override
  String get settingsCustomThemeOff => 'Не задан';

  @override
  String get settingsCustomThemeOn => 'Вкл.';

  @override
  String get customThemeHelp =>
      'Вставьте тему в виде JSON: цвета для светлого режима, тёмного или обоих, и стиль для шрифтов, углов, теней и текстуры. Всё, что не указано, берётся из цветовой схемы и вида Anchor+. Хранится на этом устройстве; тот же JSON работает в веб-версии.';

  @override
  String get customThemeJsonLabel => 'JSON темы';

  @override
  String get customThemeApply => 'Применить';

  @override
  String get customThemeReset => 'Сбросить';

  @override
  String get customThemeCopy => 'Копировать текущую тему как JSON';

  @override
  String get customThemeApplied => 'Своя тема применена';

  @override
  String customThemeAppliedNamed(String name) {
    return 'Своя тема «$name» применена';
  }

  @override
  String get customThemeRemoved => 'Своя тема удалена';

  @override
  String get customThemeCopied => 'Текущая тема скопирована как JSON';

  @override
  String customThemeNotJson(String detail) {
    return 'Неверный JSON: $detail';
  }

  @override
  String get customThemeNotObject =>
      'Тема должна быть объектом JSON с цветами \"light\" или \"dark\" либо с \"style\"';

  @override
  String customThemeUnknownKey(String key, String expected) {
    return '$key: неизвестный ключ; ожидается один из $expected';
  }

  @override
  String customThemeUnknownKeyGuess(String key, String guess, String expected) {
    return '$key: неизвестный ключ (может быть, \"$guess\"?); ожидается один из $expected';
  }

  @override
  String get customThemeNameNotText => 'name: должно быть строкой';

  @override
  String customThemeModeNotObject(String mode) {
    return '$mode: должно быть объектом с цветами';
  }

  @override
  String customThemeNotAColor(String key, String value) {
    return '$key: $value: это не цвет; используйте #rgb, #rrggbb или #rrggbbaa';
  }

  @override
  String customThemeNotALineSpacing(String value) {
    return 'lineSpacing: $value: это не \"tight\", \"default\" и не \"relaxed\"';
  }

  @override
  String get customThemeNoMode =>
      'Укажите хотя бы одно из \"light\", \"dark\" или \"style\"';

  @override
  String get customThemeStyleNotObject => 'style: должно быть объектом';

  @override
  String customThemeBadStyleValue(String key, String value, String expected) {
    return '$key: $value: это не одно из значений $expected';
  }

  @override
  String get customThemeRadiusNotValid =>
      'style.radius: должно быть числом от 0 до 40 или четырьмя углами [x, y]';

  @override
  String customThemePatternNotObject(String key) {
    return '$key: должно быть объектом с shape, size, thickness, color и opacity';
  }

  @override
  String customThemeNotNumber(String key, String min, String max) {
    return '$key: должно быть числом от $min до $max';
  }

  @override
  String customThemeNotStyleColor(String key, String value) {
    return '$key: $value: это не цвет и не ключ цвета; используйте #rgb, #rrggbb, #rrggbbaa или ключ вроде foreground';
  }

  @override
  String get customThemeShadowNotValid =>
      'style.shadow: должно быть \"none\" или объектом';

  @override
  String get settingsTheme => 'Тема';

  @override
  String get themeLight => 'Светлая';

  @override
  String get themeDark => 'Тёмная';

  @override
  String get themeAutomatic => 'Как в системе';

  @override
  String get settingsEditor => 'Редактор';

  @override
  String get settingsFont => 'Шрифт';

  @override
  String get settingsReminders => 'Напоминания';

  @override
  String get settingsMorning => 'Утро';

  @override
  String get settingsAfternoon => 'День';

  @override
  String get settingsEvening => 'Вечер';

  @override
  String get settingsNight => 'Ночь';

  @override
  String get settingsWeekStart => 'Неделя начинается с';

  @override
  String get settingsTextSize => 'Размер текста';

  @override
  String get settingsLineSpacing => 'Межстрочный интервал';

  @override
  String get settingsLineSpacingByTheme =>
      'Задано вашей своей темой. Уберите из неё \"lineSpacing\", чтобы выбрать здесь.';

  @override
  String get settingsMoveChecked => 'Перемещать отмеченные пункты вниз';

  @override
  String get settingsMoveCheckedHelp =>
      'Отмеченные пункты перемещаются ниже неотмеченных.';

  @override
  String get settingsBurnDeleted => 'Сжигать удалённые заметки';

  @override
  String get settingsBurnDeletedHelp =>
      'Удалённая заметка сгорает на месте. Если выключить, она просто исчезает.';

  @override
  String get settingsStrikeSparks => 'Искры при столкновении карточек';

  @override
  String get settingsStrikeSparksHelp =>
      'После удаления карточки ударяются о новые места, и летят искры.';

  @override
  String get settingsPreviewTitle => 'Выходные в Лиссабоне';

  @override
  String get settingsPreviewText =>
      'Берите только необходимое. Здесь крутые холмы, а трамваи забиты уже к девяти.';

  @override
  String get settingsAccount => 'Учётная запись';

  @override
  String get settingsSync => 'Синхронизация';

  @override
  String get settingsConnectServer => 'Подключиться к серверу';

  @override
  String get settingsConnectServerHelp =>
      'Синхронизируйте заметки и делитесь ими через собственный сервер Anchor+. Заметки с этого телефона переместятся в ваш аккаунт при входе.';

  @override
  String get settingsPassword => 'Пароль';

  @override
  String settingsPasswordManaged(String provider) {
    return 'Вашим паролем управляет $provider.';
  }

  @override
  String get settingsPasswordManagedElsewhere =>
      'Вашим паролем управляет внешний сервис.';

  @override
  String get settingsSignOut => 'Выйти';

  @override
  String get settingsSigningOut => 'Выход…';

  @override
  String get settingsSignOutTitle => 'Выйти из учётной записи?';

  @override
  String settingsSignOutMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Не синхронизировано $count изменений. Все изменения останутся на телефоне и синхронизируются после входа.',
      many:
          'Не синхронизировано $count изменений. Все изменения останутся на телефоне и синхронизируются после входа.',
      few:
          'Не синхронизировано $count изменения. Все изменения останутся на телефоне и синхронизируются после входа.',
      one:
          'Не синхронизировано $count изменение. Все изменения останутся на телефоне и синхронизируются после входа.',
      zero:
          'Заметки останутся на этом телефоне и синхронизируются после входа.',
    );
    return '$_temp0';
  }

  @override
  String get settingsDevices => 'Устройства';

  @override
  String get devicesTitle => 'Устройства';

  @override
  String get devicesThisPhone => 'Этот телефон';

  @override
  String devicesSignedIn(String date) {
    return 'Вход: $date';
  }

  @override
  String devicesSignedInLastActive(String date, String active) {
    return 'Вход: $date, последняя активность: $active';
  }

  @override
  String devicesSignedOut(String device) {
    return 'Выполнен выход на устройстве $device';
  }

  @override
  String devicesSignOutFailed(String device) {
    return 'Не удалось выйти на устройстве $device';
  }

  @override
  String get devicesLoadFailed => 'Не удалось загрузить устройства';

  @override
  String get devicesLoadFailedHelp =>
      'Проверьте соединение и повторите попытку.';

  @override
  String get settingsSignOutOthers => 'Выйти на других устройствах';

  @override
  String get settingsSignOutOthersTitle => 'Выйти на других устройствах?';

  @override
  String get settingsSignOutOthersMessage =>
      'В течение 15 минут на всех других телефонах, браузерах и компьютерах потребуется войти заново. На этом телефоне вход сохранится.';

  @override
  String get settingsSignOutOthersConfirm => 'Выйти на других';

  @override
  String get settingsSignOutOthersDone =>
      'Выполнен выход на других устройствах';

  @override
  String get settingsSignOutOthersFailed =>
      'Не удалось выйти на других устройствах';

  @override
  String get settingsUpdates => 'Обновления';

  @override
  String get settingsCheckForUpdates => 'Проверить обновления';

  @override
  String get settingsUpdateChecking => 'Проверка…';

  @override
  String settingsUpdateBuild(int build, String repository) {
    return 'Это сборка $build из $repository';
  }

  @override
  String get settingsCheckAutomatically => 'Проверять автоматически';

  @override
  String get settingsCheckAutomaticallyHelp =>
      'Искать новый выпуск при запуске Anchor+';

  @override
  String get settingsPreviewReleases => 'Получать предварительные выпуски';

  @override
  String get settingsPreviewReleasesHelp =>
      'Кандидаты в релизы, если ваш сервер использует образ :preview';

  @override
  String get settingsSearch => 'Искать';

  @override
  String get settingsPictureSearch => 'Поиск изображений по содержимому';

  @override
  String get settingsPictureSearchHelp =>
      'Ищите «закат у моря» или «чек» и находите заметки с такими изображениями на большинстве языков. Сервер один раз скачает модель (около 380 МБ) и просмотрит каждое изображение; ничего не покидает ваш сервер.';

  @override
  String pictureSearchDownloading(int percent) {
    return 'Скачиваем модель распознавания… $percent%';
  }

  @override
  String get pictureSearchFailed =>
      'Не удалось скачать модель распознавания. Выключите и включите функцию, чтобы повторить.';

  @override
  String pictureSearchIndexing(int indexed, int total) {
    return 'Просматриваем изображения… $indexed из $total';
  }

  @override
  String pictureSearchReady(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Все $count изображения готовы к поиску.',
      many: 'Все $count изображений готовы к поиску.',
      few: 'Все $count изображения готовы к поиску.',
      one: 'Все $count изображение готовы к поиску.',
      zero: 'Изображения станут доступны для поиска по мере добавления.',
    );
    return '$_temp0';
  }

  @override
  String get pictureSearchChangeFailed =>
      'Не удалось изменить поиск по изображениям';

  @override
  String get updateAvailable => 'Доступно обновление';

  @override
  String get updateSeeWhatsNew => 'Что нового';

  @override
  String get updateWhatsNew => 'Что нового';

  @override
  String updateMoreChanges(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'и ещё $count',
      one: 'и ещё 1',
    );
    return '$_temp0';
  }

  @override
  String get updateInstall => 'Скачать и установить';

  @override
  String updateInstallSize(int megabytes) {
    return 'Скачать и установить ($megabytes МБ)';
  }

  @override
  String updateDownloading(int percent) {
    return 'Скачивание… $percent%';
  }

  @override
  String get updateViewRelease => 'Открыть выпуск на GitHub';

  @override
  String get updateCheckFailed => 'Не удалось проверить обновления';

  @override
  String get updateDownloadFailed => 'Не удалось скачать обновление';

  @override
  String get updateUpToDate => 'Установлена последняя версия Anchor+';

  @override
  String get settingsHelp => 'Помощь';

  @override
  String get settingsLogs => 'Журналы';

  @override
  String get settingsLogsHelp => 'Сведения о работе для устранения неполадок';

  @override
  String get settingsPrivacyPolicy => 'Политика конфиденциальности';

  @override
  String get settingsPrivacyPolicyHelp =>
      'Что приложение хранит на этом телефоне и отправляет на ваш сервер';

  @override
  String get settingsSourceCode => 'Исходный код';

  @override
  String get settingsSourceCodeHelp =>
      'Свободное ПО по лицензии GNU AGPL v3, без каких-либо гарантий';

  @override
  String get settingsLicense => 'Лицензия';

  @override
  String get settingsLicenseHelp => '© Авторы Anchor+ и Anchor+';

  @override
  String get settingsOffline =>
      'Нет сети. Изменения сохраняются на этом телефоне.';

  @override
  String get settingsLocalOnly => 'Заметки хранятся только на этом телефоне.';

  @override
  String settingsSyncPaused(String reason) {
    return 'Синхронизация приостановлена. $reason';
  }

  @override
  String settingsCantReach(String host) {
    return 'Нет связи с $host';
  }

  @override
  String settingsConnectedTo(String host) {
    return 'Подключено к $host';
  }

  @override
  String settingsConnectedToVersion(String host, String version) {
    return 'Подключено к $host · Сервер $version';
  }

  @override
  String settingsAppVersion(String version) {
    return 'Anchor+ $version';
  }

  @override
  String get settingsAppNameShort => 'Anchor+';

  @override
  String get settingsTagline => 'Ваши мысли под защитой.';

  @override
  String get logsTitle => 'Журналы';

  @override
  String get logsMenuHelp =>
      'При копировании и сохранении включаются и предыдущие сеансы.';

  @override
  String get logsCopyAll => 'Копировать всё';

  @override
  String get logsSaveToFile => 'Сохранить в файл';

  @override
  String get logsClear => 'Очистить журналы';

  @override
  String get logsCopiedAll => 'Журналы скопированы, включая предыдущие сеансы';

  @override
  String get logsCopiedNewest =>
      'Скопированы последние записи. Сохраните файл, чтобы получить все записи.';

  @override
  String get logsClearTitle => 'Очистить журналы?';

  @override
  String get logsClearMessage =>
      'Все журналы на этом телефоне будут удалены. Это действие нельзя отменить.';

  @override
  String get logsCleared => 'Журналы очищены';

  @override
  String get logsSaveDialog => 'Сохранить журналы';

  @override
  String logsSaved(String name) {
    return 'Сохранено: $name';
  }

  @override
  String get logsSaveFailed => 'Не удалось сохранить журналы';

  @override
  String logsCopied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Скопировано: $count записей',
      many: 'Скопировано: $count записей',
      few: 'Скопировано: $count записи',
      one: 'Скопировано: $count запись',
    );
    return '$_temp0';
  }

  @override
  String get logsSelectTitle => 'Выберите записи журнала';

  @override
  String get logsSearch => 'Поиск по журналам';

  @override
  String get logsSelected => 'Выбранные записи';

  @override
  String get logsLevel => 'Уровень журнала';

  @override
  String get logsAll => 'Все';

  @override
  String get logsErrors => 'Ошибки';

  @override
  String get logsWarnings => 'Предупреждения';

  @override
  String get logsInfo => 'Инфо';

  @override
  String get logsDebug => 'Отладка';

  @override
  String get logsSessionNote =>
      'Показан только текущий сеанс. При копировании и сохранении включаются и предыдущие сеансы.';

  @override
  String get logsNoMatches => 'Совпадений не найдено';

  @override
  String get logsNoMatchesHelp =>
      'Попробуйте другое слово или покажите все уровни.';

  @override
  String get logsEmpty => 'Записей пока нет';

  @override
  String get logsEmptyHelp => 'Здесь появятся записи текущего сеанса.';

  @override
  String get logLevelError => 'Ошибка';

  @override
  String get logLevelWarning => 'Предупреждение';

  @override
  String get logLevelInfo => 'Информация';

  @override
  String get logLevelDebug => 'Отладка';

  @override
  String get commonToday => 'Сегодня';

  @override
  String get commonTomorrow => 'Завтра';

  @override
  String get commonNotNow => 'Не сейчас';

  @override
  String get commonLater => 'Позже';

  @override
  String get commonOk => 'ОК';

  @override
  String get commonOpenSettings => 'Открыть настройки';

  @override
  String get reminderTitle => 'Напоминание';

  @override
  String get reminderSheetSubtitle => 'Вы получите уведомление на телефоне.';

  @override
  String reminderDayTime(String day, String time) {
    return '$day, $time';
  }

  @override
  String reminderWithRepeat(String when, String repeat) {
    return '$when · $repeat';
  }

  @override
  String reminderSpoken(String when) {
    return 'Напоминание: $when';
  }

  @override
  String reminderSpokenLate(String when) {
    return 'Просроченное напоминание: $when';
  }

  @override
  String get reminderLaterToday => 'Позже сегодня';

  @override
  String get reminderThisAfternoon => 'Сегодня после обеда';

  @override
  String get reminderTonight => 'Сегодня ночью';

  @override
  String get reminderTomorrowNight => 'Завтра ночью';

  @override
  String get reminderTomorrowMorning => 'Завтра утром';

  @override
  String get reminderTomorrowAfternoon => 'Завтра после обеда';

  @override
  String get reminderTomorrowEvening => 'Завтра вечером';

  @override
  String get reminderThisEvening => 'Сегодня вечером';

  @override
  String get reminderNextWeek => 'На следующей неделе';

  @override
  String get reminderWeekend => 'В выходные';

  @override
  String get reminderNextMonth => 'Следующий месяц';

  @override
  String get reminderNone => 'Без напоминания';

  @override
  String get reminderPickTime => 'Выбрать дату и время';

  @override
  String get reminderTimePassed => 'Это время уже прошло';

  @override
  String reminderInMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Через $count минут',
      many: 'Через $count минут',
      few: 'Через $count минуты',
      one: 'Через $count минуту',
    );
    return '$_temp0';
  }

  @override
  String reminderInHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Через $count часов',
      many: 'Через $count часов',
      few: 'Через $count часа',
      one: 'Через $count час',
    );
    return '$_temp0';
  }

  @override
  String reminderInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Через $count дней',
      many: 'Через $count дней',
      few: 'Через $count дня',
      one: 'Через $count день',
    );
    return '$_temp0';
  }

  @override
  String get reminderRepeatsDaily => 'Повторяется каждый день';

  @override
  String reminderRepeatsWeekly(String weekday) {
    return 'Повторяется каждую неделю: $weekday';
  }

  @override
  String reminderRepeatsMonthly(int day) {
    return 'Повторяется каждый месяц, $day-го числа';
  }

  @override
  String reminderRepeatsMonthlyEnd(int day) {
    return 'Повторяется каждый месяц, $day-го числа или в последний день месяца';
  }

  @override
  String reminderRepeatsYearly(String date) {
    return 'Повторяется ежегодно: $date';
  }

  @override
  String get repeatOnce => 'Один раз';

  @override
  String get repeatDaily => 'Каждый день';

  @override
  String get repeatWeekly => 'Каждую неделю';

  @override
  String get repeatMonthly => 'Каждый месяц';

  @override
  String get repeatYearly => 'Каждый год';

  @override
  String get reminderWhen => 'Когда';

  @override
  String get reminderPickDate => 'Выбрать дату';

  @override
  String get reminderDate => 'Дата';

  @override
  String get reminderTime => 'Время';

  @override
  String get reminderRepeat => 'Повторять';

  @override
  String get reminderRemove => 'Удалить';

  @override
  String get reminderSetFailed => 'Не удалось установить напоминание';

  @override
  String get reminderNotifyTitle => 'Разрешить уведомления?';

  @override
  String get reminderNotifyMessage =>
      'Разрешите Anchor+ отправлять уведомления, чтобы получать напоминания на телефоне.';

  @override
  String get reminderExactTitle => 'Разрешить точные напоминания?';

  @override
  String get reminderExactMessage =>
      'Android может задерживать напоминания для экономии заряда. Разрешите точные напоминания, чтобы получать их вовремя.';

  @override
  String get reminderNotificationsOff =>
      'Уведомления отключены. Включите их в настройках телефона.';

  @override
  String get monthPrevious => 'Предыдущий месяц';

  @override
  String get monthNext => 'Следующий месяц';

  @override
  String get reminderChannelName => 'Напоминания';

  @override
  String get reminderChannelDescription =>
      'Напоминания, установленные для заметок';

  @override
  String get reminderDone => 'Готово';

  @override
  String notesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count заметок',
      many: '$count заметок',
      few: '$count заметки',
      one: '$count заметка',
    );
    return '$_temp0';
  }

  @override
  String get tagsTitle => 'Теги';

  @override
  String get tagNotesTitle => 'Теги заметок';

  @override
  String get tagSaveFailed => 'Не удалось сохранить тег';

  @override
  String get tagUpdateFailed => 'Не удалось обновить теги';

  @override
  String tagNameTaken(String name) {
    return 'Тег «$name» уже существует.';
  }

  @override
  String tagCreateNamed(String name) {
    return 'Создать «$name»';
  }

  @override
  String tagAdded(String tag) {
    return '$tag, добавлен';
  }

  @override
  String tagNotAdded(String tag) {
    return '$tag, не добавлен';
  }

  @override
  String tagAddedToSome(String tag) {
    return '$tag, добавлен к некоторым заметкам';
  }

  @override
  String get tagSearchOrCreate => 'Найти или создать тег';

  @override
  String get tagsEmpty =>
      'Тегов пока нет. Введите название, чтобы создать тег.';

  @override
  String tagSheetLabel(String name) {
    return 'Тег $name';
  }

  @override
  String get tagColor => 'Цвет';

  @override
  String get tagRename => 'Переименовать тег';

  @override
  String get tagDelete => 'Удалить тег';

  @override
  String tagDeleteTitle(String name) {
    return 'Удалить тег «$name»?';
  }

  @override
  String tagDeleteMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Тег будет убран из $count заметок. Сами заметки не будут удалены.',
      many: 'Тег будет убран из $count заметок. Сами заметки не будут удалены.',
      few: 'Тег будет убран из $count заметок. Сами заметки не будут удалены.',
      one: 'Тег будет убран из $count заметки. Сами заметки не будут удалены.',
    );
    return '$_temp0';
  }

  @override
  String get tagDeleteUnused => 'Этот тег не используется в заметках.';

  @override
  String tagDeleted(String name) {
    return 'Тег «$name» удалён';
  }

  @override
  String get tagNew => 'Новый тег';

  @override
  String tagMove(String name) {
    return 'Переместить $name';
  }

  @override
  String get tagOptions => 'Параметры тега';

  @override
  String get tagNamePreview => 'название тега';

  @override
  String get tagNameHint => 'Название тега';

  @override
  String get tagCreate => 'Создать тег';

  @override
  String get tagRenameAction => 'Переименовать';

  @override
  String get colorRed => 'Красный';

  @override
  String get colorPink => 'Розовый';

  @override
  String get colorPurple => 'Фиолетовый';

  @override
  String get colorDeepPurple => 'Тёмно-фиолетовый';

  @override
  String get colorIndigo => 'Индиго';

  @override
  String get colorBlue => 'Синий';

  @override
  String get colorLightBlue => 'Голубой';

  @override
  String get colorCyan => 'Бирюзовый';

  @override
  String get colorTeal => 'Сине-зелёный';

  @override
  String get colorGreen => 'Зелёный';

  @override
  String get colorLightGreen => 'Светло-зелёный';

  @override
  String get colorLime => 'Лаймовый';

  @override
  String get colorAmber => 'Янтарный';

  @override
  String get colorOrange => 'Оранжевый';

  @override
  String get colorDeepOrange => 'Тёмно-оранжевый';

  @override
  String get colorBrown => 'Коричневый';

  @override
  String get colorBlueGrey => 'Серо-синий';

  @override
  String get colorYellow => 'Жёлтый';

  @override
  String get syncSignedOutLead => 'Выполнен выход.';

  @override
  String get syncSignedOutText =>
      'Войдите снова, чтобы синхронизировать заметки.';

  @override
  String get syncSignInAgainTitle => 'Войти снова';

  @override
  String get syncSignInAgainMessage =>
      'Заметки останутся на этом телефоне и синхронизируются после входа.';

  @override
  String get syncServerOutdatedLead => 'Обновите сервер.';

  @override
  String get syncServerOutdatedText =>
      'Он устарел для синхронизации с этим приложением.';

  @override
  String get syncServerOutdatedTitle => 'Обновите сервер';

  @override
  String get syncServerOutdatedMessage =>
      'Сервер Anchor+ устарел для синхронизации с этим приложением. Обновите сервер, чтобы продолжить.';

  @override
  String get syncAppOutdatedLead => 'Обновите Anchor+.';

  @override
  String get syncAppOutdatedText =>
      'Приложение устарело для синхронизации с сервером.';

  @override
  String get syncAppOutdatedTitle => 'Обновите Anchor+';

  @override
  String get syncAppOutdatedMessage =>
      'Приложение устарело для синхронизации с сервером Anchor+. Обновите приложение, чтобы продолжить.';

  @override
  String syncPausedMessage(String reason) {
    return '$reason Пока что заметки останутся на этом телефоне.';
  }

  @override
  String get reminderAdd => 'Добавить напоминание';

  @override
  String get commonYesterday => 'Вчера';

  @override
  String peopleCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count человек',
      many: '$count человек',
      few: '$count человека',
      one: '$count человек',
    );
    return '$_temp0';
  }

  @override
  String wordsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count слов',
      many: '$count слов',
      few: '$count слова',
      one: '$count слово',
    );
    return '$_temp0';
  }

  @override
  String get notesBackToTop => 'Наверх';

  @override
  String get notesSelectTitle => 'Выберите заметки';

  @override
  String get noteUntitled => 'Без названия';

  @override
  String namesTwo(String first, String second) {
    return '$first и $second';
  }

  @override
  String namesMore(String first, String second, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$first, $second и ещё $count человека',
      many: '$first, $second и ещё $count человек',
      few: '$first, $second и ещё $count человека',
      one: '$first, $second и ещё $count человек',
    );
    return '$_temp0';
  }

  @override
  String get shareOnlyYou => 'Эту заметку видите только вы.';

  @override
  String get shareLoadFailed =>
      'Не удалось загрузить список пользователей с доступом.';

  @override
  String shareSharedWith(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Доступ предоставлен $count людям.',
      many: 'Доступ предоставлен $count людям.',
      few: 'Доступ предоставлен $count людям.',
      one: 'Доступ предоставлен $count человеку.',
    );
    return '$_temp0';
  }

  @override
  String shareSharedWithOffline(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Доступ предоставлен $count людям. Подключитесь к сети, чтобы узнать, у кого есть доступ.',
      many:
          'Доступ предоставлен $count людям. Подключитесь к сети, чтобы узнать, у кого есть доступ.',
      few:
          'Доступ предоставлен $count людям. Подключитесь к сети, чтобы узнать, у кого есть доступ.',
      one:
          'Доступ предоставлен $count человеку. Подключитесь к сети, чтобы узнать, у кого есть доступ.',
    );
    return '$_temp0';
  }

  @override
  String shareSharedWithNames(String names) {
    return 'Доступ предоставлен: $names';
  }

  @override
  String shareSharedWithCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Доступ предоставлен $count пользователям',
      many: 'Доступ предоставлен $count пользователям',
      few: 'Доступ предоставлен $count пользователям',
      one: 'Доступ предоставлен $count пользователю',
    );
    return '$_temp0';
  }

  @override
  String get shareCanView => 'Может просматривать';

  @override
  String get shareCanEdit => 'Может редактировать';

  @override
  String get shareLink => 'Ссылка';

  @override
  String get shareLinkAnyone => 'Все, у кого есть ссылка';

  @override
  String get shareLinkOff => 'Выкл.';

  @override
  String get shareLinkOffHint => 'Открыть могут только добавленные вами люди';

  @override
  String get shareLinkViewHint =>
      'Любой по ссылке может читать её без аккаунта';

  @override
  String get shareLinkEditHint =>
      'Любой по ссылке может менять заголовок и текст';

  @override
  String get shareLinkAccess => 'Доступ по ссылке';

  @override
  String shareLinkChangeAccess(String access) {
    return '$access. Изменить доступ по ссылке';
  }

  @override
  String get shareLinkCopy => 'Копировать ссылку';

  @override
  String get shareLinkShareIt => 'Отправить ссылку';

  @override
  String get shareLinkCopied => 'Ссылка скопирована';

  @override
  String get shareLinkMade => 'Ссылка создана и скопирована';

  @override
  String get shareLinkTurnedOff =>
      'Ссылка отключена и больше не открывает заметку';

  @override
  String get shareLinkNowCanView =>
      'Теперь любой по ссылке может просматривать';

  @override
  String get shareLinkNowCanEdit =>
      'Теперь любой по ссылке может редактировать';

  @override
  String get shareLinkFailed => 'Не удалось изменить ссылку';

  @override
  String get shareLinkLoadFailed => 'Не удалось загрузить ссылку на заметку.';

  @override
  String get shareLinkOpens => 'Открыть может любой, у кого есть ссылка.';

  @override
  String dayTodayAt(String time) {
    return 'Сегодня в $time';
  }

  @override
  String dayYesterdayAt(String time) {
    return 'Вчера в $time';
  }

  @override
  String dayOnAt(String date, String time) {
    return '$date в $time';
  }

  @override
  String get editedToday => 'Изменено сегодня';

  @override
  String get editedYesterday => 'Изменено вчера';

  @override
  String editedOn(String date) {
    return 'Изменено: $date';
  }

  @override
  String get editedJustNow => 'Изменено только что';

  @override
  String editedMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Изменено $count минут назад',
      many: 'Изменено $count минут назад',
      few: 'Изменено $count минуты назад',
      one: 'Изменено $count минуту назад',
    );
    return '$_temp0';
  }

  @override
  String editedTodayAt(String time) {
    return 'Изменено сегодня в $time';
  }

  @override
  String editedYesterdayAt(String time) {
    return 'Изменено вчера в $time';
  }

  @override
  String editedOnAt(String date, String time) {
    return 'Изменено $date в $time';
  }

  @override
  String trashRule(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Заметки здесь удаляются через $count дней.',
      many: 'Заметки здесь удаляются через $count дней.',
      few: 'Заметки здесь удаляются через $count дня.',
      one: 'Заметки здесь удаляются через $count день.',
    );
    return '$_temp0';
  }

  @override
  String trashEmpty(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Удалённые заметки хранятся здесь $count дней.',
      many: 'Удалённые заметки хранятся здесь $count дней.',
      few: 'Удалённые заметки хранятся здесь $count дня.',
      one: 'Удалённые заметки хранятся здесь $count день.',
    );
    return '$_temp0';
  }

  @override
  String trashDaysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count дней',
      many: '$count дней',
      few: '$count дня',
      one: '$count день',
    );
    return '$_temp0';
  }

  @override
  String trashDeletesOn(String date) {
    return 'Дата удаления: $date';
  }

  @override
  String trashDeletesAfter(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Будет удалено через $count дней.',
      many: 'Будет удалено через $count дней.',
      few: 'Будет удалено через $count дня.',
      one: 'Будет удалено через $count день.',
    );
    return '$_temp0';
  }

  @override
  String historyKept(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Версия сохраняется при каждом изменении заметки и хранится $count дней.',
      many:
          'Версия сохраняется при каждом изменении заметки и хранится $count дней.',
      few:
          'Версия сохраняется при каждом изменении заметки и хранится $count дня.',
      one:
          'Версия сохраняется при каждом изменении заметки и хранится $count день.',
    );
    return '$_temp0';
  }

  @override
  String historyLimit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Изменения старше чем $count дней удаляются.',
      many: 'Изменения старше чем $count дней удаляются.',
      few: 'Изменения старше чем $count дня удаляются.',
      one: 'Изменения старше чем $count день удаляются.',
    );
    return '$_temp0';
  }

  @override
  String get historyEarlier => 'Предыдущая версия';

  @override
  String get historyNotSaved => 'Не сохранено';

  @override
  String get historyBeforeRestore => 'До восстановления';

  @override
  String get historySomeone => 'Кто-то';

  @override
  String get historyYou => 'Вы';

  @override
  String get navNotes => 'Заметки';

  @override
  String get navArchive => 'Архив';

  @override
  String get navTrash => 'Корзина';

  @override
  String drawerAccount(String name) {
    return '$name, настройки';
  }

  @override
  String shareNowCanView(String person) {
    return '$person теперь может просматривать';
  }

  @override
  String shareNowCanEdit(String person) {
    return '$person теперь может редактировать';
  }

  @override
  String get revisionComparedCurrent => 'В сравнении с текущей версией';

  @override
  String revisionComparedTodayAt(String time) {
    return 'В сравнении с версией за сегодня в $time';
  }

  @override
  String revisionComparedYesterdayAt(String time) {
    return 'В сравнении с версией за вчера в $time';
  }

  @override
  String revisionComparedOnAt(String date, String time) {
    return 'В сравнении с версией за $date в $time';
  }

  @override
  String get listArchiveLine => 'Скрыто из заметок';

  @override
  String listTrashLine(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Удаляется через $count дней',
      many: 'Удаляется через $count дней',
      few: 'Удаляется через $count дня',
      one: 'Удаляется через $count день',
    );
    return '$_temp0';
  }

  @override
  String get listOfflineSaved => 'Нет сети · изменения сохраняются на телефоне';

  @override
  String listOfflineChanges(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Нет сети · осталось синхронизировать: $count изменений',
      many: 'Нет сети · осталось синхронизировать: $count изменений',
      few: 'Нет сети · осталось синхронизировать: $count изменения',
      one: 'Нет сети · осталось синхронизировать: $count изменение',
    );
    return '$_temp0';
  }

  @override
  String get listSyncFailed => 'Не удалось синхронизировать';

  @override
  String listTitleMenu(String title) {
    return '$title, открыть меню';
  }

  @override
  String get searchNotes => 'Поиск заметок';

  @override
  String get searchArchive => 'Поиск в архиве';

  @override
  String get searchTrash => 'Поиск в корзине';

  @override
  String get actionTag => 'Тег';

  @override
  String get actionPin => 'Закрепить';

  @override
  String get actionUnpin => 'Открепить';

  @override
  String get actionColor => 'Цвет';

  @override
  String get actionSend => 'Отправить';

  @override
  String get actionMakeCopy => 'Создать копию';

  @override
  String get actionPrint => 'Распечатать';

  @override
  String get notePrintEmpty => 'Печатать пока нечего';

  @override
  String get notePrintLocked => 'Эта заметка заблокирована.';

  @override
  String get notePrintFailed => 'Не удалось напечатать';

  @override
  String get noteSendEmpty => 'Отправлять пока нечего';

  @override
  String get noteCopyMade => 'Это ваша копия';

  @override
  String get noteCopyFailed =>
      'Не удалось создать копию. Для этого нужно подключение к серверу.';

  @override
  String notesColorChanged(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Цвет изменён у $count заметки',
      many: 'Цвет изменён у $count заметок',
      few: 'Цвет изменён у $count заметок',
      one: 'Цвет изменён у $count заметки',
    );
    return '$_temp0';
  }

  @override
  String notesColorChangedExcept(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Цвет изменён. $count заметки, открытые вам только для просмотра, остались как были',
      many:
          'Цвет изменён. $count заметок, открытых вам только для просмотра, остались как были',
      few:
          'Цвет изменён. $count заметки, открытые вам только для просмотра, остались как были',
      one:
          'Цвет изменён. $count заметка, открытая вам только для просмотра, осталась как была',
    );
    return '$_temp0';
  }

  @override
  String notesColorUnchanged(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Этими заметками с вами поделились только для просмотра, поэтому их цвет изменить нельзя',
      one:
          'Этой заметкой с вами поделились только для просмотра, поэтому её цвет изменить нельзя',
    );
    return '$_temp0';
  }

  @override
  String get actionShare => 'Поделиться';

  @override
  String get actionHistory => 'История версий';

  @override
  String get actionUncheckAll => 'Снять все отметки';

  @override
  String get actionSortByName => 'Сортировать от А до Я';

  @override
  String get actionDeleteChecked => 'Удалить отмеченные пункты';

  @override
  String get actionShowCheckboxes => 'Показать флажки';

  @override
  String get actionHideCheckboxes => 'Скрыть флажки';

  @override
  String get actionArchive => 'В архив';

  @override
  String get actionUnarchive => 'Извлечь из архива';

  @override
  String get actionDelete => 'Удалить';

  @override
  String get actionRemove => 'Убрать';

  @override
  String get actionRestore => 'Восстановить';

  @override
  String get actionDeletePermanently => 'Удалить навсегда';

  @override
  String notesPinned(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Закреплено: $count заметок',
      many: 'Закреплено: $count заметок',
      few: 'Закреплено: $count заметки',
      one: 'Закреплено: $count заметка',
    );
    return '$_temp0';
  }

  @override
  String notesUnpinned(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Откреплено: $count заметок',
      many: 'Откреплено: $count заметок',
      few: 'Откреплено: $count заметки',
      one: 'Откреплено: $count заметка',
    );
    return '$_temp0';
  }

  @override
  String notesArchived(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Архивировано: $count заметок',
      many: 'Архивировано: $count заметок',
      few: 'Архивировано: $count заметки',
      one: 'Архивировано: $count заметка',
    );
    return '$_temp0';
  }

  @override
  String notesUnarchived(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Извлечено из архива: $count заметок',
      many: 'Извлечено из архива: $count заметок',
      few: 'Извлечено из архива: $count заметки',
      one: 'Извлечено из архива: $count заметка',
    );
    return '$_temp0';
  }

  @override
  String itemsUnchecked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Сняты отметки: $count пунктов',
      many: 'Сняты отметки: $count пунктов',
      few: 'Сняты отметки: $count пункта',
      one: 'Сняты отметки: $count пункт',
    );
    return '$_temp0';
  }

  @override
  String checkboxesShown(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Добавлено $count флажка',
      many: 'Добавлено $count флажков',
      few: 'Добавлено $count флажка',
      one: 'Добавлен $count флажок',
    );
    return '$_temp0';
  }

  @override
  String checkboxesHidden(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Убрано $count флажка',
      many: 'Убрано $count флажков',
      few: 'Убрано $count флажка',
      one: 'Убран $count флажок',
    );
    return '$_temp0';
  }

  @override
  String itemsSortedByName(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Отсортировано $count пункта по алфавиту',
      many: 'Отсортировано $count пунктов по алфавиту',
      few: 'Отсортировано $count пункта по алфавиту',
      one: 'Отсортирован $count пункт по алфавиту',
    );
    return '$_temp0';
  }

  @override
  String get itemsAlreadySorted => 'Уже отсортировано по алфавиту';

  @override
  String checkedItemsDeleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Удалено $count отмеченных пункта',
      many: 'Удалено $count отмеченных пунктов',
      few: 'Удалено $count отмеченных пункта',
      one: 'Удалён $count отмеченный пункт',
    );
    return '$_temp0';
  }

  @override
  String itemChecked(String item) {
    return 'Отмечено: «$item»';
  }

  @override
  String notesRestored(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Восстановлено: $count заметок',
      many: 'Восстановлено: $count заметок',
      few: 'Восстановлено: $count заметки',
      one: 'Восстановлено: $count заметка',
    );
    return '$_temp0';
  }

  @override
  String get noteRestoredFollow => 'Перейти к ней';

  @override
  String notesDeletedForever(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Удалено навсегда: $count заметок',
      many: 'Удалено навсегда: $count заметок',
      few: 'Удалено навсегда: $count заметки',
      one: 'Удалено навсегда: $count заметка',
    );
    return '$_temp0';
  }

  @override
  String notesMovedToTrash(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Перемещено в корзину: $count заметок',
      many: 'Перемещено в корзину: $count заметок',
      few: 'Перемещено в корзину: $count заметки',
      one: 'Перемещено в корзину: $count заметка',
    );
    return '$_temp0';
  }

  @override
  String notesRemovedFromYours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Убрано из ваших заметок: $count заметок',
      many: 'Убрано из ваших заметок: $count заметок',
      few: 'Убрано из ваших заметок: $count заметки',
      one: 'Убрано из ваших заметок: $count заметка',
    );
    return '$_temp0';
  }

  @override
  String notesTrashedMixed(String moved, String removed) {
    return '$moved $removed';
  }

  @override
  String notesMovedToTrashPart(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'В корзину перемещено: $count заметок.',
      many: 'В корзину перемещено: $count заметок.',
      few: 'В корзину перемещено: $count заметки.',
      one: 'В корзину перемещено: $count заметка.',
    );
    return '$_temp0';
  }

  @override
  String notesRemovedPart(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Убрано из ваших заметок: $count заметок.',
      many: 'Убрано из ваших заметок: $count заметок.',
      few: 'Убрано из ваших заметок: $count заметки.',
      one: 'Убрано из ваших заметок: $count заметка.',
    );
    return '$_temp0';
  }

  @override
  String get notesRemoveSharedTitle => 'Убрать заметку из ваших заметок?';

  @override
  String get notesRemoveSharedMessage =>
      'Чтобы снова её увидеть, владелец должен повторно предоставить вам доступ.';

  @override
  String notesDeleteTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Удалить $count заметок?',
      many: 'Удалить $count заметок?',
      few: 'Удалить $count заметки?',
      one: 'Удалить $count заметку?',
    );
    return '$_temp0';
  }

  @override
  String notesDeleteSharedMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Из вашего списка исчезнет $count заметок.',
      many: 'Из вашего списка исчезнет $count заметок.',
      few: 'Из вашего списка исчезнут $count заметки.',
      one: 'Из вашего списка исчезнет $count заметка.',
    );
    return '$_temp0 Чтобы восстановить доступ, попросите владельца каждой заметки снова поделиться ею.';
  }

  @override
  String get notesDeleteForeverOneTitle => 'Удалить заметку навсегда?';

  @override
  String notesDeleteFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Не удалось удалить заметки',
      one: 'Не удалось удалить заметку',
    );
    return '$_temp0';
  }

  @override
  String notesDeleteForeverTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Удалить навсегда $count заметок?',
      many: 'Удалить навсегда $count заметок?',
      few: 'Удалить навсегда $count заметки?',
      one: 'Удалить навсегда $count заметку?',
    );
    return '$_temp0';
  }

  @override
  String notesDeleteForeverMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Это действие нельзя отменить. Люди, с которыми вы поделились этими заметками, тоже потеряют доступ.',
      one:
          'Это действие нельзя отменить. Люди, с которыми вы поделились этой заметкой, тоже потеряют доступ.',
    );
    return '$_temp0';
  }

  @override
  String get trashEmptyAction => 'Очистить корзину';

  @override
  String get trashNothing => 'Нечего удалять';

  @override
  String get trashEmptyTitle => 'Очистить корзину?';

  @override
  String trashEmptyMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Будет удалено навсегда: $count заметок. Это действие нельзя отменить.',
      many:
          'Будет удалено навсегда: $count заметок. Это действие нельзя отменить.',
      few:
          'Будет удалено навсегда: $count заметки. Это действие нельзя отменить.',
      one:
          'Будет удалено навсегда: $count заметка. Это действие нельзя отменить.',
    );
    return '$_temp0';
  }

  @override
  String get trashEmptied => 'Корзина очищена';

  @override
  String get listSelectNotes => 'Выберите заметки';

  @override
  String get listViewOptions => 'Параметры отображения';

  @override
  String get listPressBackAgainToExit => 'Нажмите «Назад» ещё раз, чтобы выйти';

  @override
  String searchTag(String tag) {
    return 'Поиск #$tag';
  }

  @override
  String get syncOverwroteLead => 'Изменено в двух местах';

  @override
  String syncOverwroteText(String title) {
    return 'Ваши изменения в «$title» заменили сделанные в другом месте. Нажмите, чтобы увидеть их в истории.';
  }

  @override
  String syncOverwroteManyText(int count) {
    return 'Ваши изменения в заметках ($count) заменили сделанные в другом месте. Нажмите, чтобы увидеть историю первой.';
  }

  @override
  String searchNoResults(String query) {
    return 'Нет результатов по запросу «$query»';
  }

  @override
  String get searchNoResultsHelp =>
      'Проверьте написание или попробуйте другие слова.';

  @override
  String get searchRegexInvalidHelp =>
      'Это неверное регулярное выражение, поэтому поиск выполнен по тексту как есть. Проверьте шаблон или отключите «Регулярное выражение».';

  @override
  String get archiveEmptyTitle => 'Нет заметок в архиве';

  @override
  String get archiveEmptyHelp =>
      'Архивируйте заметки, которые хотите сохранить, но не хотите видеть каждый день.';

  @override
  String get trashEmptyStateTitle => 'Корзина пуста';

  @override
  String tagEmptyTitle(String tag) {
    return 'Нет заметок с тегом #$tag';
  }

  @override
  String get tagEmptyHelp =>
      'Новые заметки, созданные здесь, получат этот тег.';

  @override
  String get notesLoading => 'Загрузка заметок';

  @override
  String get notesEmptyTitle => 'Заметок пока нет';

  @override
  String get notesEmptyHelp =>
      'Нажмите «Новая заметка», чтобы создать первую заметку.';

  @override
  String get notesLoadFailedTitle => 'Не удалось загрузить заметки';

  @override
  String get notesLoadFailedHelp =>
      'Проверьте подключение и повторите попытку.';

  @override
  String get notesLoadPausedHelp =>
      'Заметки появятся здесь после синхронизации.';

  @override
  String get noteNewList => 'Новый список';

  @override
  String get noteNew => 'Новая заметка';

  @override
  String get noteNewKinds => 'Новый список или заметка с камеры';

  @override
  String get cardNotSynced => 'Ещё не синхронизировано';

  @override
  String cardPictures(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count изображений',
      many: '$count изображений',
      few: '$count изображения',
      one: '$count изображение',
    );
    return '$_temp0';
  }

  @override
  String cardAttachments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count вложений',
      many: '$count вложений',
      few: '$count вложения',
      one: '$count вложение',
    );
    return '$_temp0';
  }

  @override
  String cardTickItem(String item) {
    return 'Отметить: $item';
  }

  @override
  String cardUntickItem(String item) {
    return 'Снять отметку: $item';
  }

  @override
  String cardOpenPicture(int number) {
    return 'Открыть изображение $number';
  }

  @override
  String shareSharedBy(String name) {
    return 'Заметкой делится $name';
  }

  @override
  String get actionSharing => 'Общий доступ';

  @override
  String get actionMoveToTrash => 'В корзину';

  @override
  String get actionRemoveFromMine => 'Убрать из моих заметок';

  @override
  String get readOnlyInTrash => 'В корзине.';

  @override
  String get readOnlyViewOnly => 'Только просмотр.';

  @override
  String get readOnlyOwnerEdits => 'Редактировать может только владелец.';

  @override
  String readOnlySharedBy(String name) {
    return 'Поделился: $name.';
  }

  @override
  String get noteArchived => 'В архиве';

  @override
  String get tagAdd => 'Добавить тег';

  @override
  String tagRemoveNamed(String tag) {
    return 'Убрать $tag';
  }

  @override
  String get starterList => 'Список';

  @override
  String get starterAttachment => 'Изображение или аудио';

  @override
  String get attachmentPictureDeleted => 'Изображение удалено';

  @override
  String get attachmentVoiceDeleted => 'Голосовая заметка удалена';

  @override
  String get attachmentAddLabel => 'Добавить изображение, запись или файл';

  @override
  String get attachmentAdd => 'Добавить';

  @override
  String get pullOffline =>
      'Нет подключения к интернету. Изменения сохраняются на этом телефоне.';

  @override
  String get pullNoServer => 'Сервера нет, всё уже актуально';

  @override
  String get pullSyncing => 'Синхронизация…';

  @override
  String get pullUpToDate => 'Всё синхронизировано';

  @override
  String get pullFailed =>
      'Не удалось синхронизировать. Изменения сохраняются на этом телефоне.';

  @override
  String get searchClear => 'Очистить поиск';

  @override
  String get searchFilter => 'Фильтровать заметки';

  @override
  String searchFiltersOn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Фильтры заметок, включено $count фильтра',
      many: 'Фильтры заметок, включено $count фильтров',
      few: 'Фильтры заметок, включено $count фильтра',
      one: 'Фильтры заметок, включён $count фильтр',
    );
    return '$_temp0';
  }

  @override
  String get searchNoMatches => 'Нет подходящих заметок';

  @override
  String get searchNoMatchesHelp =>
      'Отключите фильтр, чтобы увидеть больше заметок.';

  @override
  String get filterTitle => 'Фильтровать заметки';

  @override
  String get filterHelp => 'Показывать только подходящие заметки';

  @override
  String filterCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Включено $count фильтра',
      many: 'Включено $count фильтров',
      few: 'Включено $count фильтра',
      one: 'Включён $count фильтр',
    );
    return '$_temp0';
  }

  @override
  String get debugRecordingTitle => 'Запись для отладки';

  @override
  String get debugStopRecording => 'Остановить запись для отладки';

  @override
  String get debugDiscard => 'Удалить';

  @override
  String get debugDiscardTitle => 'Удалить запись?';

  @override
  String get debugDiscardMessage =>
      'Запись и отмеченные проблемы будут потеряны.';

  @override
  String get debugShareFile => 'Поделиться файлом';

  @override
  String get debugPlay => 'Воспроизвести';

  @override
  String get debugPause => 'Пауза';

  @override
  String debugProblemHere(String time) {
    return 'Проблема здесь ($time)';
  }

  @override
  String debugProblemAt(String time) {
    return 'Проблема на $time';
  }

  @override
  String get debugExpectation => 'Ожидание';

  @override
  String get debugExpectationHint => 'Что должно было произойти?';

  @override
  String get debugAdd => 'Добавить';

  @override
  String get debugNoExpectation => '(ожидание не указано)';

  @override
  String get debugProblemsHint =>
      'Перейдите к месту, где что-то пошло не так, и нажмите «Проблема здесь».\nНа видео текст и изображения закрашены серым; в отчёт не попадает то, что вы написали.';

  @override
  String get debugCreateIssue => 'Создать issue';

  @override
  String get debugSaveReport => 'Сохранить отладочный отчёт';

  @override
  String get debugBuilding => 'Формируем отчёт…';

  @override
  String get debugShareFailed => 'Не удалось поделиться отчётом';

  @override
  String get debugGithubFailed => 'Не удалось открыть GitHub';

  @override
  String get debugBuildFailed => 'Не удалось сформировать отчёт';

  @override
  String get actionMerge => 'Объединить';

  @override
  String notesMerged(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Объединено $count заметки',
      many: 'Объединено $count заметок',
      few: 'Объединены $count заметки',
      one: 'Объединена $count заметка',
    );
    return '$_temp0';
  }

  @override
  String notesMergedKeptPictures(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Объединено $count заметки; изображения остаются со своими заметками в корзине',
      many:
          'Объединено $count заметок; изображения остаются со своими заметками в корзине',
      few:
          'Объединены $count заметки; изображения остаются со своими заметками в корзине',
      one:
          'Объединена $count заметка; изображения остаются со своими заметками в корзине',
    );
    return '$_temp0';
  }

  @override
  String get notesMergePickTwo =>
      'Выберите две или более заметки для объединения';

  @override
  String get notesMergeOwnOnly => 'Объединять можно только свои заметки';

  @override
  String get notesMergeFrozen =>
      'Сначала разморозьте замороженные заметки, затем объедините их';

  @override
  String get notesMergeLocked =>
      'Сначала откройте заблокированные заметки, затем объедините их';

  @override
  String get notesMergeFailed => 'Не удалось объединить заметки';

  @override
  String get filterSecrets => 'Секреты';

  @override
  String get filterSecretsHelp => 'Ключи, токены, идентификаторы и пароли';

  @override
  String get filterSearch => 'Искать';

  @override
  String get filterRegex => 'Регулярное выражение';

  @override
  String get filterMatchCase => 'Учитывать регистр';

  @override
  String get searchHintRegex => 'Поиск по регулярному выражению';

  @override
  String get searchHintMatchCase => 'Поиск с учётом регистра';

  @override
  String get searchHintRegexMatchCase =>
      'Регулярное выражение с учётом регистра';

  @override
  String get searchRegexIncomplete =>
      'Регулярное выражение ещё не закончено: ищется текст как есть';

  @override
  String get filterHas => 'Содержит';

  @override
  String get filterPictures => 'Изображения';

  @override
  String get filterChecklists => 'Списки задач';

  @override
  String get filterReminders => 'Напоминания';

  @override
  String get filterTag => 'Тег';

  @override
  String get filterClear => 'Очистить фильтры';

  @override
  String get lineText => 'Текст';

  @override
  String get lineH1 => 'Заголовок 1';

  @override
  String get lineH2 => 'Заголовок 2';

  @override
  String get lineH3 => 'Заголовок 3';

  @override
  String get lineChecklist => 'Список задач';

  @override
  String get lineBullet => 'Маркированный список';

  @override
  String get lineNumbered => 'Нумерованный список';

  @override
  String get lineQuote => 'Цитата';

  @override
  String get lineCode => 'Блок кода';

  @override
  String get editorLink => 'Ссылка';

  @override
  String get slashWordsChecklist =>
      'todo to-do task checkbox list задача список флажок';

  @override
  String get slashWordsH1 => 'h1 title заголовок';

  @override
  String get slashWordsH2 => 'h2 subtitle subheading подзаголовок';

  @override
  String get slashWordsH3 => 'h3 subheading подзаголовок';

  @override
  String get slashWordsBullet => 'unordered ul dashes маркированный список';

  @override
  String get slashWordsNumbered => 'ordered ol нумерованный список';

  @override
  String get slashWordsQuote => 'blockquote citation цитата';

  @override
  String get slashWordsCode => 'pre snippet код';

  @override
  String get slashWordsText => 'paragraph plain normal body текст абзац';

  @override
  String get slashDate => 'Сегодняшняя дата';

  @override
  String get slashWordsDate => 'date today now day дата сегодня сейчас день';

  @override
  String get slashWordsLink => 'url web address ссылка адрес';

  @override
  String get slashWordsAttachment =>
      'image img photo file voice recording attachment изображение фото файл аудио запись вложение';

  @override
  String get barFormatting => 'Форматирование';

  @override
  String get barList => 'Список';

  @override
  String get barSelected => 'Выделенный текст';

  @override
  String get barStyles => 'Стили текста';

  @override
  String get barColors => 'Цвета выделения';

  @override
  String get barLineStyles => 'Стили строк';

  @override
  String get toolOutdent => 'Уменьшить отступ';

  @override
  String get toolIndent => 'Увеличить отступ';

  @override
  String get toolBold => 'Полужирный';

  @override
  String get toolItalic => 'Курсив';

  @override
  String get toolUnderline => 'Подчёркивание';

  @override
  String get toolStrikethrough => 'Зачёркивание';

  @override
  String get toolInlineCode => 'Встроенный код';

  @override
  String get toolHighlight => 'Выделить цветом';

  @override
  String get toolAlignLeft => 'По левому краю';

  @override
  String get toolAlignCenter => 'По центру';

  @override
  String get toolAlignRight => 'По правому краю';

  @override
  String get toolAlignJustify => 'По ширине';

  @override
  String get toolTextStyle => 'Цвет и шрифт';

  @override
  String get textStyleNone => 'Не задан';

  @override
  String get textStyleDefault => 'По умолчанию';

  @override
  String get textStyleColor => 'Цвет текста';

  @override
  String get textStyleFont => 'Шрифт';

  @override
  String get textFontComic => 'Comic Sans';

  @override
  String get textFontHandwriting => 'Рукописный';

  @override
  String get textFontTypewriter => 'Печатная машинка';

  @override
  String get textFontRounded => 'Округлый';

  @override
  String get textFontSlab => 'Брусковый';

  @override
  String get textFontMarker => 'Маркер';

  @override
  String get textStyleCustomHighlight => 'Свой цвет выделения';

  @override
  String get textStyleCustomColor => 'Свой цвет текста';

  @override
  String get colorGray => 'Серый';

  @override
  String get colorPickerHue => 'Оттенок';

  @override
  String get colorPickerSaturation => 'Насыщенность';

  @override
  String get colorPickerLightness => 'Светлота';

  @override
  String get colorPickerBadHex => 'Используйте #rgb или #rrggbb';

  @override
  String get colorPickerApply => 'Применить';

  @override
  String get toolRemoveHighlight => 'Убрать выделение';

  @override
  String get toolClearFormatting => 'Очистить форматирование';

  @override
  String get toolRedo => 'Повторить';

  @override
  String get toolHideKeyboard => 'Скрыть клавиатуру';

  @override
  String get editorEmptyItem => 'Пустой пункт';

  @override
  String get editorLinkCopied => 'Ссылка скопирована';

  @override
  String get editorAddItem => 'Добавить пункт';

  @override
  String editorCheckedItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count отмеченных пунктов',
      many: '$count отмеченных пунктов',
      few: '$count отмеченных пункта',
      one: '$count отмеченный пункт',
    );
    return '$_temp0';
  }

  @override
  String get linkAdd => 'Добавить ссылку';

  @override
  String get linkEdit => 'Изменить ссылку';

  @override
  String get linkTextHint => 'Текст';

  @override
  String get commonOpen => 'Открыть';

  @override
  String get commonEdit => 'Изменить';

  @override
  String get commonRemove => 'Убрать';

  @override
  String get editorSlashHint => 'Введите / для дополнительных действий';

  @override
  String get editorPastePicture => 'Вставить изображение';

  @override
  String get editorPlaceholder => 'Начните писать';

  @override
  String get commonTryAgain => 'Повторить';

  @override
  String get historyCurrent => 'Текущая версия';

  @override
  String get historySavedOnPhone => 'Сохранено на этом телефоне';

  @override
  String get historyNoChanges => 'Нет изменений';

  @override
  String get historyEmptyTitle => 'Предыдущих версий пока нет';

  @override
  String get historyFetchFailed =>
      'Не удалось проверить версии с других устройств.';

  @override
  String get historyOffline =>
      'Подключитесь к интернету, чтобы увидеть версии с других устройств.';

  @override
  String diffAdded(int count) {
    return 'Добавлено: $count';
  }

  @override
  String diffRemoved(int count) {
    return 'Удалено: $count';
  }

  @override
  String diffChanged(int count) {
    return 'Изменено: $count';
  }

  @override
  String diffLinesAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Добавлено: $count строк',
      many: 'Добавлено: $count строк',
      few: 'Добавлено: $count строки',
      one: 'Добавлено: $count строка',
    );
    return '$_temp0';
  }

  @override
  String diffLinesRemoved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Удалено: $count строк',
      many: 'Удалено: $count строк',
      few: 'Удалено: $count строки',
      one: 'Удалено: $count строка',
    );
    return '$_temp0';
  }

  @override
  String diffLinesChanged(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Изменено: $count строк',
      many: 'Изменено: $count строк',
      few: 'Изменено: $count строки',
      one: 'Изменено: $count строка',
    );
    return '$_temp0';
  }

  @override
  String diffShowUnchanged(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Показать $count неизменённых строк',
      many: 'Показать $count неизменённых строк',
      few: 'Показать $count неизменённые строки',
      one: 'Показать $count неизменённую строку',
    );
    return '$_temp0';
  }

  @override
  String diffUnchanged(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count неизменённых строк',
      many: '$count неизменённых строк',
      few: '$count неизменённые строки',
      one: '$count неизменённая строка',
    );
    return '$_temp0';
  }

  @override
  String get diffAddedMark => 'Добавлено:';

  @override
  String get diffRemovedMark => 'Удалено:';

  @override
  String get diffChangedMark => 'Изменено:';

  @override
  String get diffCheckedMark => 'Отмечено:';

  @override
  String get diffUncheckedMark => 'Не отмечено:';

  @override
  String get diffRemovedTitle => 'Удалённый заголовок:';

  @override
  String get diffAddedTitle => 'Добавленный заголовок:';

  @override
  String get revisionNotSavedLead => 'Не сохранено.';

  @override
  String get revisionNotSavedText =>
      'Изменение не сохранено, поскольку заметка была изменена на другом устройстве раньше. Восстановите эту версию или скопируйте нужное.';

  @override
  String get revisionAlreadyMatches => 'Заметка уже соответствует этой версии';

  @override
  String get revisionRestoreFailed => 'Не удалось восстановить эту версию';

  @override
  String get revisionRestoring => 'Восстановление…';

  @override
  String get revisionBackToList => 'Вернуться к списку версий';

  @override
  String get revisionNewer => 'Более новая версия';

  @override
  String get revisionOlder => 'Более старая версия';

  @override
  String revisionPosition(int index, int count) {
    return '$index из $count';
  }

  @override
  String get revisionGone => 'Эта версия больше недоступна.';

  @override
  String get revisionSameAsNext => 'Текст совпадает со следующей версией.';

  @override
  String get revisionSameAsCurrent => 'Текст совпадает с текущей версией.';

  @override
  String get revisionEmpty => 'Эта версия пуста.';

  @override
  String shareFailed(String name) {
    return 'Не удалось предоставить доступ: $name';
  }

  @override
  String shareAccessFor(String name) {
    return 'Доступ для $name';
  }

  @override
  String shareRevoked(String name) {
    return 'Доступ отозван: $name';
  }

  @override
  String shareRevokeFailed(String name) {
    return 'Не удалось отозвать доступ: $name';
  }

  @override
  String shareChangeFailed(String name) {
    return 'Не удалось изменить права доступа: $name';
  }

  @override
  String get shareSubtitle =>
      'Добавленные люди увидят эту заметку в своём списке.';

  @override
  String get shareOffline =>
      'Подключитесь к интернету, чтобы поделиться заметкой.';

  @override
  String get shareSearchHint => 'Добавить людей по имени или адресу почты';

  @override
  String get shareNoMatches =>
      'Никого не найдено. Можно добавить только пользователей с учётной записью на этом сервере.';

  @override
  String get shareRecent => 'С кем вы недавно делились';

  @override
  String get sharePeople => 'Люди';

  @override
  String shareAddPerson(String name) {
    return 'Добавить $name';
  }

  @override
  String get shareWithAccess => 'Люди с доступом';

  @override
  String shareYou(String name) {
    return '$name (вы)';
  }

  @override
  String get shareOwner => 'Владелец';

  @override
  String shareChangeAccess(String permission, String name) {
    return '$permission. Изменить доступ для $name';
  }

  @override
  String get commonOffline => 'Нет сети';

  @override
  String commonDeleteItem(String name) {
    return 'Удалить $name';
  }

  @override
  String get commonMoveUp => 'Переместить выше';

  @override
  String get commonMoveDown => 'Переместить ниже';

  @override
  String get commonMoveToTop => 'Переместить в начало';

  @override
  String get commonMoveToBottom => 'Переместить в конец';

  @override
  String commonPosition(int index, int count) {
    return '$index из $count';
  }

  @override
  String get addToNote => 'Добавить в заметку';

  @override
  String get addPhotoUnsupported =>
      'Не удалось добавить фото. Попробуйте JPEG или PNG.';

  @override
  String get addMicDenied =>
      'Разрешите доступ к микрофону в настройках, чтобы записывать аудио';

  @override
  String get addTakePhoto => 'Сделать фото';

  @override
  String get addChoosePhoto => 'Выбрать фото';

  @override
  String get addRecordAudio => 'Записать аудио';

  @override
  String get recordingTitle => 'Запись';

  @override
  String get recordingHelp =>
      'Говорите обычным голосом. До загрузки запись хранится на этом телефоне.';

  @override
  String get recordingReviewTitle => 'Ваша запись';

  @override
  String recordingReviewHelp(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count секунд. Прослушайте запись, затем сохраните её или запишите заново.',
      many:
          '$count секунд. Прослушайте запись, затем сохраните её или запишите заново.',
      few:
          '$count секунды. Прослушайте запись, затем сохраните её или запишите заново.',
      one:
          '$count секунда. Прослушайте запись, затем сохраните её или запишите заново.',
    );
    return '$_temp0';
  }

  @override
  String get recordingStoppedAtLimit =>
      'Достигнута максимальная длительность. Прослушайте запись, затем сохраните её или запишите заново.';

  @override
  String recordingElapsed(String time) {
    return 'Запись, $time';
  }

  @override
  String get recordingStop => 'Остановить';

  @override
  String get recordingDiscard => 'Отменить';

  @override
  String get recordingAgain => 'Ещё раз';

  @override
  String get voiceOffline =>
      'Голосовую заметку можно будет прослушать после подключения к сети';

  @override
  String get voiceNote => 'Голосовая заметка';

  @override
  String get voiceLoadFailed => 'Не удалось загрузить';

  @override
  String get attachmentUploading => 'Загрузка…';

  @override
  String get attachmentUploadFailed => 'Не удалось загрузить';

  @override
  String voicePosition(String name) {
    return 'Позиция в $name';
  }

  @override
  String audioSave(String name) {
    return 'Сохранить $name';
  }

  @override
  String get audioSaveDialog => 'Сохранить аудио';

  @override
  String audioSaved(String name) {
    return 'Сохранено: $name';
  }

  @override
  String get audioSaveFailed => 'Не удалось сохранить аудио';

  @override
  String get pictureAllowPhotos =>
      'Разрешите доступ к фотографиям в настройках, чтобы сохранять изображения';

  @override
  String get pictureCopy => 'Копировать изображение';

  @override
  String get pictureCopied => 'Изображение скопировано';

  @override
  String get pictureCopyFailed => 'Не удалось скопировать изображение';

  @override
  String get pictureSaved => 'Сохранено в фото';

  @override
  String get pictureSaveFailed => 'Не удалось сохранить изображение';

  @override
  String get pictureOffline => 'Изображение появится после подключения к сети';

  @override
  String get pictureLoadFailed => 'Не удалось загрузить изображение';

  @override
  String get pictureShowTags => 'Показать распознанные метки';

  @override
  String get pictureHideTags => 'Скрыть распознанные метки';

  @override
  String get pictureFindingTags => 'Поиск меток';

  @override
  String get pictureTagsFailed => 'Не удалось получить метки';

  @override
  String get pictureTagsNotYet =>
      'Это изображение ещё не обработано. Повторите попытку чуть позже.';

  @override
  String pictureSearchTag(String tag) {
    return 'Искать $tag в своих заметках';
  }

  @override
  String get pictureGrabText => 'Извлечь текст из изображения';

  @override
  String get pictureReadingText => 'Читаем текст на изображении';

  @override
  String get pictureOpenNote => 'Открыть заметку';

  @override
  String get pictureTextAdded => 'Текст добавлен в заметку';

  @override
  String get pictureNoText => 'На этом изображении текст не найден';

  @override
  String get pictureTextFailed => 'Не удалось прочитать это изображение';

  @override
  String get pictureSelectText => 'Выделить текст';

  @override
  String pictureWordsSelected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Выделено $count слова',
      many: 'Выделено $count слов',
      few: 'Выделено $count слова',
      one: 'Выделено $count слово',
    );
    return '$_temp0';
  }

  @override
  String get pictureSelectHint =>
      'Удерживайте слово и проведите, чтобы выделить текст, или удерживайте рядом и проведите, чтобы обвести рамкой';

  @override
  String get pictureInsertText => 'Вставить в заметку';

  @override
  String get pictureTextCopied => 'Текст скопирован';

  @override
  String get pictureSaveToPhotos => 'Сохранить в фото';

  @override
  String attachmentRetry(String name) {
    return 'Повторить: $name';
  }

  @override
  String pictureOpen(String name) {
    return '$name, открыть';
  }

  @override
  String get groupPinned => 'Закреплённые';

  @override
  String get groupOthers => 'Остальные';

  @override
  String get groupArchived => 'В архиве';

  @override
  String get groupPictureMatches => 'Изображения, которые могут подойти';

  @override
  String get noteBackground => 'Фон';

  @override
  String get notePattern => 'Узор';

  @override
  String get noteColorDefault => 'По умолчанию';

  @override
  String get patternDots => 'Точки';

  @override
  String get patternGrid => 'Сетка';

  @override
  String get patternLines => 'Линии';

  @override
  String get patternWaves => 'Волны';

  @override
  String get patternGroceries => 'Продукты';

  @override
  String get patternMusic => 'Музыка';

  @override
  String get patternTravel => 'Путешествия';

  @override
  String get patternCode => 'Код';

  @override
  String get viewLayout => 'Расположение';

  @override
  String get viewMasonry => 'Плитка';

  @override
  String get viewGrid => 'Сетка';

  @override
  String get viewList => 'Список';

  @override
  String get viewSortBy => 'Сортировка';

  @override
  String get viewDateEdited => 'По дате изменения';

  @override
  String get viewDateCreated => 'По дате создания';

  @override
  String get viewTitle => 'По названию';

  @override
  String get viewSize => 'Размер';

  @override
  String get viewLargestFirst => 'Сначала большие';

  @override
  String get viewSmallestFirst => 'Сначала маленькие';

  @override
  String get viewAtoZ => 'От А до Я';

  @override
  String get viewZtoA => 'От Я до А';

  @override
  String get viewNewestFirst => 'Сначала новые';

  @override
  String get viewOldestFirst => 'Сначала старые';

  @override
  String get noteUnsynced => 'Изменения ещё не синхронизированы';

  @override
  String get noteOnThisPhone => 'На этом телефоне';

  @override
  String get noteGone => 'Заметка больше недоступна';

  @override
  String get reminderRemoved => 'Напоминание удалено';

  @override
  String get versionRestored => 'Версия восстановлена';

  @override
  String get attachmentPictureAdded => 'Изображение добавлено';

  @override
  String get attachmentVoiceAdded => 'Голосовая заметка добавлена';

  @override
  String get attachmentPictureAddedOffline =>
      'Изображение добавлено. Оно загрузится после подключения к сети.';

  @override
  String get attachmentVoiceAddedOffline =>
      'Голосовая заметка добавлена. Она загрузится после подключения к сети.';

  @override
  String get attachmentPictureAddFailed => 'Не удалось добавить изображение';

  @override
  String get attachmentVoiceAddFailed =>
      'Не удалось добавить голосовую заметку';

  @override
  String get attachmentAudioAdded => 'Аудиофайл добавлен';

  @override
  String get attachmentAudioAddedOffline =>
      'Аудиофайл добавлен. Он загрузится после подключения к сети.';

  @override
  String get attachmentAudioAddFailed => 'Не удалось добавить аудиофайл';

  @override
  String get attachmentTooBig => 'Нельзя добавить файл размером более 50 МБ.';

  @override
  String get attachmentAudioDeleted => 'Аудиофайл удалён';

  @override
  String get audioFileOffline =>
      'Аудиофайл можно будет прослушать после подключения к сети';

  @override
  String get noteTitleHint => 'Заголовок';

  @override
  String get viewOrder => 'Порядок';

  @override
  String get viewCards => 'Карточки';

  @override
  String get viewCardPictures => 'Изображения на карточках';

  @override
  String get viewCardPicturesHelp =>
      'Показывать изображения заметки на её карточке';

  @override
  String get slashMenuLabel => 'Вставить';

  @override
  String get slashNoResults => 'Ничего не найдено';

  @override
  String get noteColor => 'Цвет';

  @override
  String cardChecked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Выполнено: $count',
    );
    return '$_temp0';
  }

  @override
  String cardAllChecked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Выполнено всё: $count',
    );
    return '$_temp0';
  }

  @override
  String get shareSheetTitle => 'Новая заметка';

  @override
  String shareTag(String name) {
    return 'Тег $name';
  }

  @override
  String get shareSignIn =>
      'Войдите в Anchor+, чтобы сохранить то, чем вы делитесь.';

  @override
  String get shareOpenApp => 'Открыть Anchor+';

  @override
  String get shareNothing => 'Здесь нет ничего, что Anchor+ может сохранить.';

  @override
  String shareNotAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Не удалось добавить: $count файлов.',
      many: 'Не удалось добавить: $count файлов.',
      few: 'Не удалось добавить: $count файла.',
      one: 'Не удалось добавить: $count файл.',
    );
    return '$_temp0';
  }

  @override
  String shareUnsupported(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Нельзя добавить: $count файлов. Anchor+ поддерживает изображения и аудио.',
      many:
          'Нельзя добавить: $count файлов. Anchor+ поддерживает изображения и аудио.',
      few:
          'Нельзя добавить: $count файла. Anchor+ поддерживает изображения и аудио.',
      one:
          'Нельзя добавить: $count файл. Anchor+ поддерживает изображения и аудио.',
    );
    return '$_temp0';
  }

  @override
  String shareTooBig(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Размер превышает 50 МБ, поэтому нельзя добавить: $count файлов.',
      many: 'Размер превышает 50 МБ, поэтому нельзя добавить: $count файлов.',
      few: 'Размер превышает 50 МБ, поэтому нельзя добавить: $count файла.',
      one: 'Размер превышает 50 МБ, поэтому нельзя добавить: $count файл.',
    );
    return '$_temp0';
  }

  @override
  String get shareOverLimit => 'Добавляются только первые 20 файлов.';

  @override
  String shareRemoveItem(String name) {
    return 'Удалить $name';
  }

  @override
  String get actionLock => 'Блокировка';

  @override
  String get actionChangeLock => 'Изменить блокировку';

  @override
  String get actionRemoveLock => 'Снять блокировку';

  @override
  String get lockSheetTitle => 'Блокировка';

  @override
  String get lockSheetChangeTitle => 'Изменить блокировку';

  @override
  String get lockSheetSubtitle => 'Чем открывается заметка';

  @override
  String get lockKindBiometric => 'Отпечаток пальца или лицо';

  @override
  String get lockKindBiometricHelp => 'Или блокировка экрана вашего телефона';

  @override
  String get lockKindPin => 'PIN-код';

  @override
  String get lockKindPinHelp => 'Один PIN-код для всех заблокированных заметок';

  @override
  String get lockKindPattern => 'Узор';

  @override
  String get lockKindPatternHelp =>
      'Один графический ключ для всех заблокированных заметок';

  @override
  String get lockKindTap => 'Просто нажатие';

  @override
  String get lockKindTapHelp => 'Скрывает заметку, пока вы не нажмёте';

  @override
  String noteLockedWith(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'biometric': 'Заблокирована отпечатком пальца или лицом',
      'pin': 'Заблокирована PIN-кодом',
      'pattern': 'Заблокирована графическим ключом',
      'other': 'Заблокирована, открывается нажатием',
    });
    return '$_temp0';
  }

  @override
  String noteLockChanged(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'biometric': 'Теперь заблокирована отпечатком пальца или лицом',
      'pin': 'Теперь заблокирована PIN-кодом',
      'pattern': 'Теперь заблокирована графическим ключом',
      'other': 'Теперь заблокирована, открывается нажатием',
    });
    return '$_temp0';
  }

  @override
  String get noteLockRemoved => 'Блокировка снята';

  @override
  String notesLocked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Заблокировано $count заметки',
      many: 'Заблокировано $count заметок',
      few: 'Заблокированы $count заметки',
      one: 'Заблокирована $count заметка',
    );
    return '$_temp0';
  }

  @override
  String notesLockedSome(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Заблокировано $count заметки. Не открытые вами заблокированные заметки сохраняют свою блокировку.',
      many:
          'Заблокировано $count заметок. Не открытые вами заблокированные заметки сохраняют свою блокировку.',
      few:
          'Заблокированы $count заметки. Не открытые вами заблокированные заметки сохраняют свою блокировку.',
      one:
          'Заблокирована $count заметка. Не открытые вами заблокированные заметки сохраняют свою блокировку.',
    );
    return '$_temp0';
  }

  @override
  String notesLockOpenFirst(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Откройте эти заметки, чтобы изменить блокировку',
      one: 'Откройте эту заметку, чтобы изменить блокировку',
    );
    return '$_temp0';
  }

  @override
  String lockNeedsServer(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'pin': 'Для установки PIN-кода нужно подключение к серверу',
      'other': 'Для установки графического ключа нужно подключение к серверу',
    });
    return '$_temp0';
  }

  @override
  String lockChangeNeedsServer(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'pin': 'Для изменения PIN-кода нужно подключение к серверу',
      'other': 'Для изменения графического ключа нужно подключение к серверу',
    });
    return '$_temp0';
  }

  @override
  String get lockUntitled => 'Заблокированная заметка';

  @override
  String get lockTapToUnlock => 'Нажмите, чтобы разблокировать';

  @override
  String get lockUnlock => 'Разблокировать';

  @override
  String get lockEnterPin => 'Введите PIN-код';

  @override
  String get lockDrawPattern => 'Нарисуйте графический ключ';

  @override
  String get lockUseBiometric =>
      'Используйте отпечаток пальца, лицо или блокировку экрана';

  @override
  String lockBiometricReason(String title) {
    return 'Разблокировать «$title»';
  }

  @override
  String get lockTooManyTries =>
      'Слишком много попыток. Разблокируйте телефон и повторите.';

  @override
  String get lockCantCheck =>
      'На этом телефоне пока не проверить. Подключитесь к интернету и повторите попытку.';

  @override
  String lockWrong(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'pin': 'Неверный PIN-код',
      'other': 'Неверный графический ключ',
    });
    return '$_temp0';
  }

  @override
  String get lockPatternGrid =>
      'Поле графического ключа. Проведите не менее чем по 4 точкам.';

  @override
  String get lockPinErase => 'Удалить цифру';

  @override
  String lockPinDigits(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count цифры',
      many: '$count цифр',
      few: '$count цифры',
      one: '$count цифра',
      zero: 'Нет цифр',
    );
    return '$_temp0';
  }

  @override
  String lockSetupTitle(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'pin': 'PIN-код',
      'other': 'Графический ключ',
    });
    return '$_temp0';
  }

  @override
  String lockSetupChoose(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'pin': 'Придумайте PIN-код',
      'other': 'Нарисуйте графический ключ',
    });
    return '$_temp0';
  }

  @override
  String lockSetupChooseNew(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'pin': 'Придумайте новый PIN-код',
      'other': 'Нарисуйте новый графический ключ',
    });
    return '$_temp0';
  }

  @override
  String lockSetupConfirm(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'pin': 'Введите PIN-код ещё раз',
      'other': 'Нарисуйте графический ключ ещё раз',
    });
    return '$_temp0';
  }

  @override
  String get lockSetupCurrentHelp => 'Тот, что используется сейчас';

  @override
  String lockSetupChooseHelp(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'pin':
          'От 4 до 12 цифр. Открывает все заметки, заблокированные PIN-кодом.',
      'other':
          'Соедините не менее 4 точек. Открывает все заметки, заблокированные графическим ключом.',
    });
    return '$_temp0';
  }

  @override
  String get lockSetupConfirmHelp => 'Для надёжности';

  @override
  String lockSetupNotYours(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'pin': 'Это не ваш PIN-код',
      'other': 'Это не ваш графический ключ',
    });
    return '$_temp0';
  }

  @override
  String lockSetupBadShape(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'pin': 'Используйте от 4 до 12 цифр',
      'other': 'Соедините не менее 4 точек, каждую один раз',
    });
    return '$_temp0';
  }

  @override
  String lockSetupMismatch(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'pin': 'PIN-коды не совпали. Повторите попытку.',
      'other': 'Ключи не совпали. Повторите попытку.',
    });
    return '$_temp0';
  }

  @override
  String get lockSetupForgot => 'Забыли? Используйте пароль';

  @override
  String get lockSetupPasswordTitle => 'Пароль вашего аккаунта';

  @override
  String lockErrorWrongProof(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'pin': 'Неверный PIN-код или пароль',
      'other': 'Неверный графический ключ или пароль',
    });
    return '$_temp0';
  }

  @override
  String lockErrorInvalid(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'pin': 'PIN-код: от 4 до 12 цифр',
      'other': 'Графический ключ соединяет не менее 4 точек',
    });
    return '$_temp0';
  }

  @override
  String get lockErrorUnsupported =>
      'Ваш сервер пока не поддерживает блокировку заметок';

  @override
  String lockErrorOffline(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'pin': 'Не удалось сохранить PIN-код. Нужно подключение к серверу.',
      'other':
          'Не удалось сохранить графический ключ. Нужно подключение к серверу.',
    });
    return '$_temp0';
  }

  @override
  String lockSaved(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'pin': 'PIN-код сохранён',
      'other': 'Графический ключ сохранён',
    });
    return '$_temp0';
  }

  @override
  String get settingsNoteLocks => 'Блокировка заметок';

  @override
  String settingsLockSet(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'pin': 'Задать PIN-код',
      'other': 'Задать графический ключ',
    });
    return '$_temp0';
  }

  @override
  String settingsLockChange(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'pin': 'Изменить PIN-код',
      'other': 'Изменить графический ключ',
    });
    return '$_temp0';
  }

  @override
  String settingsLockHelp(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'pin': 'Открывает заметки, заблокированные PIN-кодом',
      'other': 'Открывает заметки, заблокированные графическим ключом',
    });
    return '$_temp0';
  }

  @override
  String get cardLocked => 'Заблокирована';

  @override
  String get cardUnlocked => 'Заблокирована, открыта до выключения экрана';

  @override
  String get settingsBackup => 'Резервная копия';

  @override
  String get backupExport => 'Экспортировать копию';

  @override
  String get backupExportHelp =>
      'Сохранить все заметки, теги, изображения и записи в файл';

  @override
  String get backupExporting => 'Создаём резервную копию…';

  @override
  String get backupSaveTitle => 'Сохранить резервную копию';

  @override
  String backupSaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'В копию сохранено $count заметки',
      many: 'В копию сохранено $count заметок',
      few: 'В копию сохранены $count заметки',
      one: 'В копию сохранена $count заметка',
    );
    return '$_temp0';
  }

  @override
  String backupMissingFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count вложения не было на этом телефоне, и получить его не удалось.',
      many:
          '$count вложений не было на этом телефоне, и получить их не удалось.',
      few:
          '$count вложений не было на этом телефоне, и получить их не удалось.',
      one:
          '$count вложения не было на этом телефоне, и получить его не удалось.',
    );
    return '$_temp0';
  }

  @override
  String get backupExportFailed => 'Не удалось создать резервную копию';

  @override
  String get backupRestore => 'Восстановить из копии';

  @override
  String get backupRestoreHelp =>
      'Вернуть заметки из файла резервной копии. Имеющиеся заметки останутся как есть';

  @override
  String get backupRestoring => 'Восстановление…';

  @override
  String get backupPickTitle => 'Выберите резервную копию Anchor+';

  @override
  String get backupOpenFailed => 'Не удалось открыть файл';

  @override
  String backupRestored(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Восстановлено $count заметки',
      many: 'Восстановлено $count заметок',
      few: 'Восстановлены $count заметки',
      one: 'Восстановлена $count заметка',
    );
    return '$_temp0';
  }

  @override
  String backupAlreadyHere(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count уже были здесь.',
      many: '$count уже были здесь.',
      few: '$count уже были здесь.',
      one: '$count уже была здесь.',
    );
    return '$_temp0';
  }

  @override
  String get backupNothingToRestore =>
      'Восстанавливать нечего: все заметки уже здесь';

  @override
  String get backupRestoreFailed => 'Не удалось восстановить из копии';

  @override
  String get backupNotABackup =>
      'Этот файл не является резервной копией Anchor+';

  @override
  String get backupDamaged => 'Эта резервная копия повреждена';

  @override
  String get backupTooNew =>
      'Эта копия создана более новой версией Anchor+. Обновите приложение, чтобы восстановить её.';

  @override
  String get attachmentFileAdded => 'Файл добавлен';

  @override
  String get attachmentFileAddedOffline =>
      'Файл добавлен. Он загрузится после подключения к сети.';

  @override
  String get attachmentFileAddFailed => 'Не удалось добавить файл';

  @override
  String get attachmentFileDeleted => 'Файл удалён';

  @override
  String attachmentsAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Добавлено $count вложения',
      many: 'Добавлено $count вложений',
      few: 'Добавлено $count вложения',
      one: 'Добавлено $count вложение',
    );
    return '$_temp0';
  }

  @override
  String attachmentsAddedOffline(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Добавлено $count вложения. Они загрузятся после подключения к сети.',
      many:
          'Добавлено $count вложений. Они загрузятся после подключения к сети.',
      few:
          'Добавлено $count вложения. Они загрузятся после подключения к сети.',
      one:
          'Добавлено $count вложение. Оно загрузится после подключения к сети.',
    );
    return '$_temp0';
  }

  @override
  String get pictureInTextCamera => 'Сделать снимок';

  @override
  String get pictureInTextChoose => 'Выбрать изображения';

  @override
  String get pictureCrop => 'Обрезать';

  @override
  String get pictureCropReset => 'Сбросить';

  @override
  String get cameraFlashOff => 'Вспышка выключена';

  @override
  String get cameraFlashOn => 'Вспышка включена';

  @override
  String get cameraNone => 'Камера не найдена';

  @override
  String get cameraNoPermission =>
      'Anchor+ нужно разрешение на камеру, чтобы делать снимки';

  @override
  String get cameraFailed => 'Не удалось запустить камеру';

  @override
  String get cameraSwitch => 'Переключить камеру';

  @override
  String get cameraShutter => 'Сделать снимок';

  @override
  String get cameraPointAtPage => 'Наведите на страницу';

  @override
  String get cameraPageFound => 'Страница найдена';

  @override
  String cameraTaken(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Сделано $count снимка',
      many: 'Сделано $count снимков',
      few: 'Сделано $count снимка',
      one: 'Сделан $count снимок',
    );
    return '$_temp0';
  }

  @override
  String cameraPicturesAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Добавлено $count изображения',
      many: 'Добавлено $count изображений',
      few: 'Добавлено $count изображения',
      one: 'Добавлено $count изображение',
    );
    return '$_temp0';
  }

  @override
  String get inlinePicture => 'Изображение';

  @override
  String get inlinePictureRetake => 'Переснять';

  @override
  String get inlinePictureMirrorHorizontally => 'Отразить по горизонтали';

  @override
  String get inlinePictureMirrorVertically => 'Отразить по вертикали';

  @override
  String get inlinePictureAddCaption => 'Добавить подпись';

  @override
  String get inlinePictureEditCaption => 'Изменить подпись';

  @override
  String get inlinePictureCaptionHint => 'Подпись';

  @override
  String get inlinePictureChangeFailed => 'Не удалось изменить изображение';

  @override
  String get inlinePictureResize => 'Изменить размер изображения';

  @override
  String get fileOffline => 'Этот файл откроется после подключения к сети';

  @override
  String get fileLoadFailed => 'Не удалось загрузить файл';

  @override
  String get fileNoApp =>
      'Ни одно приложение на телефоне его не открывает. Лучше сохраните его.';

  @override
  String get fileSaveDialog => 'Сохранить файл';

  @override
  String fileSaved(String name) {
    return 'Сохранено: $name';
  }

  @override
  String get fileSaveFailed => 'Не удалось сохранить файл';

  @override
  String fileOpen(String name) {
    return 'Открыть $name';
  }

  @override
  String fileSave(String name) {
    return 'Сохранить $name';
  }

  @override
  String get addTakeSeveral => 'Снять несколько';

  @override
  String get addFiles => 'Файлы';

  @override
  String get addFolder => 'Папка';

  @override
  String get addFolderFailed => 'Не удалось прочитать эту папку';

  @override
  String get addFolderEmpty => 'Эта папка пуста';

  @override
  String get actionAddImage => 'Добавить изображение';

  @override
  String get actionTakePicture => 'Сделать снимок';

  @override
  String get actionTakeSeveral => 'Снять несколько';

  @override
  String get actionFreeze => 'Заморозить';

  @override
  String get actionUnfreeze => 'Разморозить';

  @override
  String get noteFreezeHelp =>
      'Никто не сможет изменить или удалить её, пока вы не разморозите';

  @override
  String get noteFreezeFailed =>
      'Не удалось заморозить. Нужно подключение к серверу.';

  @override
  String get noteUnfreezeFailed =>
      'Не удалось разморозить. Нужно подключение к серверу.';

  @override
  String notesFrozen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Заморожено $count заметки',
      many: 'Заморожено $count заметок',
      few: 'Заморожены $count заметки',
      one: 'Заморожена $count заметка',
    );
    return '$_temp0';
  }

  @override
  String notesUnfrozen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Разморожено $count заметки',
      many: 'Разморожено $count заметок',
      few: 'Разморожены $count заметки',
      one: 'Разморожена $count заметка',
    );
    return '$_temp0';
  }

  @override
  String notesFrozenStay(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Замороженные заметки нельзя удалить. Сначала разморозьте их.',
      one: 'Замороженную заметку нельзя удалить. Сначала разморозьте её.',
    );
    return '$_temp0';
  }

  @override
  String get notesLockOrFreeze => 'Заблокировать или заморозить';

  @override
  String get readOnlyFrozenByOwner =>
      'Владелец заморозил её, поэтому изменить её нельзя.';

  @override
  String get notePublicCanView =>
      'Публичная: любой по ссылке может просматривать';

  @override
  String get notePublicCanEdit =>
      'Публичная: любой по ссылке может редактировать';

  @override
  String get cardFrozen => 'Заморожена';

  @override
  String get noteNewCamera => 'Заметка с камеры';

  @override
  String get actionReminder => 'Напоминание';

  @override
  String get actionCheckboxes => 'Флажки';

  @override
  String get actionModifyQuickActions => 'Настроить быстрые действия';

  @override
  String get settingsQuickActions => 'Быстрые действия';

  @override
  String get settingsQuickActionsHelp =>
      'В верхней панели заметки, в этом порядке. Помещается до 5. Перетаскивайте, чтобы изменить порядок.';

  @override
  String get settingsQuickActionsEmpty => 'Нет. Всё находится в «Ещё».';

  @override
  String get settingsMoreActions => 'В меню «Ещё»';

  @override
  String get settingsMoreActionsHelp =>
      'Отключите действие, чтобы нигде его не показывать. Нажмите +, чтобы добавить его на верхнюю панель.';

  @override
  String get settingsQuickActionsReset => 'Сбросить быстрые действия';

  @override
  String settingsAddToBar(String action) {
    return 'Добавить «$action» на верхнюю панель';
  }

  @override
  String settingsMoveAction(String action) {
    return 'Переместить «$action»';
  }

  @override
  String settingsRemoveFromBar(String action) {
    return 'Убрать «$action» с верхней панели';
  }

  @override
  String get settingsCopySetup => 'Копировать настройку';

  @override
  String get settingsPasteSetup => 'Вставить настройку';

  @override
  String get settingsSetupCopied => 'Быстрые действия скопированы';

  @override
  String get settingsSetupPasted => 'Быстрые действия вставлены';

  @override
  String get settingsSetupPasteFailed =>
      'В буфере обмена нет скопированных быстрых действий';

  @override
  String get authMagicCodeUsed =>
      'Срок действия этого QR-кода или ссылки для входа истёк. Создайте новые в настройках веб-версии.';

  @override
  String get magicLoginScan => 'Сканировать QR-код';

  @override
  String get magicLoginScanTitle => 'Отсканируйте QR-код для входа';

  @override
  String get magicLoginScanHint =>
      'В веб-версии откройте настройки и нажмите «Показать QR-код» в разделе входа на телефоне. Затем наведите на него камеру.';

  @override
  String get magicLoginNotOurs =>
      'Этот QR-код не для входа. Используйте код из настроек веб-версии.';

  @override
  String get magicLoginNoPermission =>
      'Anchor+ нужно разрешение на камеру, чтобы отсканировать QR-код';

  @override
  String get magicLoginSigningIn => 'Вход…';

  @override
  String get magicLoginAlreadySignedIn =>
      'Вход уже выполнен. Сначала выйдите, чтобы использовать ссылку для входа.';

  @override
  String liveImageConnecting(String device) {
    return 'Подключение: $device…';
  }

  @override
  String liveImageWaiting(String device) {
    return 'Ожидание: $device. Откройте там Anchor+, чтобы показать изображение.';
  }

  @override
  String liveImageScreenPaused(String device) {
    return '$device сейчас не транслирует экран.';
  }

  @override
  String liveImageCameraPaused(String device) {
    return '$device сейчас не может показать камеру.';
  }

  @override
  String get liveImageSomeDevice => 'устройство, добавившее его';

  @override
  String get liveImageBadge => 'В эфире';

  @override
  String get liveImageCamera => 'Камера в реальном времени';

  @override
  String get liveImageScreen => 'Трансляция экрана';

  @override
  String get liveImageSoundOn => 'Включить звук';

  @override
  String get liveImageSoundOff => 'Выключить звук';

  @override
  String get liveImageMicMuted => 'Микрофон выключен';

  @override
  String liveImageViewers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count зрителя',
      many: '$count зрителей',
      few: '$count зрителя',
      one: '$count зритель',
      zero: 'Никто не смотрит',
    );
    return '$_temp0';
  }

  @override
  String get liveImageStillKept => 'Всё равно добавлено во вложения';

  @override
  String get liveImageStillFailed =>
      'Не удалось сохранить кадр живого изображения';

  @override
  String get liveImageCameraOff => 'Ваша камера выключена.';

  @override
  String get liveImageTurnCameraOn => 'Включить камеру';

  @override
  String get liveImageCameraFailed => 'Не удалось включить камеру';

  @override
  String get liveImageMute => 'Выключить микрофон';

  @override
  String get liveImageUnmute => 'Включить микрофон';

  @override
  String get addLiveCamera => 'Камера в реальном времени';

  @override
  String get liveCameraTitle => 'Камера в реальном времени';

  @override
  String get liveCameraSubtitle =>
      'Показывает в заметке камеру этого телефона в реальном времени на всех устройствах, где она открыта, пока Anchor+ открыт здесь.';

  @override
  String get liveCameraFront => 'Передняя';

  @override
  String get liveCameraBack => 'Назад';

  @override
  String get liveCameraMic => 'Микрофон';

  @override
  String get liveCameraMicHint =>
      'Передаёт и звук этого телефона; во время трансляции его можно отключить.';

  @override
  String get liveCameraAdd => 'Добавить в заметку';

  @override
  String get liveCameraNoCamera => 'Не удалось включить ни одну камеру.';

  @override
  String get flowchart => 'Блок-схема';

  @override
  String get slashWordsFlowchart =>
      'flowchart diagram chart flow process boxes arrows decision блок-схема диаграмма процесс стрелки';

  @override
  String get flowchartNew => 'Новая блок-схема';

  @override
  String get flowchartEdit => 'Изменить блок-схему';

  @override
  String get flowchartAdd => 'Добавить';

  @override
  String get flowchartStep => 'Шаг';

  @override
  String get flowchartDecision => 'Решение';

  @override
  String get flowchartEnd => 'Конец';

  @override
  String get flowchartStartOrEnd => 'Начало или конец';

  @override
  String get flowchartWrite => 'Написать';

  @override
  String get flowchartNextStep => 'Следующий шаг';

  @override
  String get flowchartFit => 'Показать всё';

  @override
  String get flowchartRemove => 'Удалить схему';

  @override
  String get flowchartBoxText => 'Текст в блоке';

  @override
  String get flowchartArrowText => 'Текст на стрелке';

  @override
  String get flowchartArrowHint => 'Подпись, например «да»';

  @override
  String get flowchartDiscardTitle => 'Отменить изменения?';

  @override
  String get flowchartDiscardMessage =>
      'Изменения этой блок-схемы не сохранены.';

  @override
  String get flowchartDiscard => 'Отменить изменения';

  @override
  String get flowchartRemoveTitle => 'Удалить блок-схему?';

  @override
  String get flowchartRemoveMessage =>
      'Схема будет убрана из заметки. Отмена в заметке вернёт её.';

  @override
  String flowchartCanvas(int boxes, int arrows) {
    return 'Блок-схема: блоков $boxes, стрелок $arrows. Нажмите блок, чтобы выбрать его, нажмите ещё раз, чтобы писать.';
  }

  @override
  String flowchartLabel(String name) {
    return 'Блок-схема: $name';
  }

  @override
  String get flowchartOpenHint => 'Открывает блок-схему для редактирования';

  @override
  String get pageScanTitle => 'Сканировать страницу';

  @override
  String get pageScanStraighten => 'Выровнять';

  @override
  String get pageScanWhole => 'Всё изображение';

  @override
  String get pageScanFinding => 'Ищем страницу…';

  @override
  String get pageScanFound => 'Перетащите угол, чтобы подогнать к странице.';

  @override
  String get pageScanNotFound =>
      'Страница не найдена. Перетащите углы на углы страницы.';

  @override
  String get pageScanCorner => 'Угол страницы';

  @override
  String get inlinePictureStraighten => 'Выровнять страницу';

  @override
  String get scanTitle => 'Сканирование';

  @override
  String get scanNew => 'Новый скан';

  @override
  String get scanAdd => 'Добавить';

  @override
  String get scanDocument => 'Сканировать документ';

  @override
  String get scanPage => 'Страница';

  @override
  String scanPageNumber(int number, int count) {
    return 'Страница $number из $count';
  }

  @override
  String scanPageNumberShort(int number) {
    return 'Страница $number';
  }

  @override
  String scanPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count страницы',
      many: '$count страниц',
      few: '$count страницы',
      one: '$count страница',
    );
    return '$_temp0';
  }

  @override
  String get scanBrightness => 'Яркость';

  @override
  String get scanContrast => 'Контраст';

  @override
  String get scanCleanup => 'Выровнять фон';

  @override
  String get scanThreshold => 'Чернила';

  @override
  String get scanCorners => 'Углы';

  @override
  String get scanTurnLeft => 'Повернуть влево';

  @override
  String get scanTurnRight => 'Повернуть вправо';

  @override
  String get scanProfileBw => 'Ч/Б';

  @override
  String get scanProfileWhiteboard => 'Доска';

  @override
  String get scanProfileText => 'Цветной текст';

  @override
  String get scanProfileColor => 'Полный цвет';

  @override
  String get scanLookForAll => 'Для всех страниц';

  @override
  String get scanMovePage => 'Переместить страницу';

  @override
  String get scanDeletePage => 'Удалить страницу';

  @override
  String get scanNameHint => 'Название для PDF';

  @override
  String get scanPhotoMissing =>
      'Некоторых фото ещё нет на этом телефоне. Повторите попытку чуть позже.';

  @override
  String get scanPdfFailed => 'Не удалось создать PDF.';

  @override
  String get scanSharePdf => 'Поделиться PDF';

  @override
  String get scanSavePdf => 'Сохранить PDF';

  @override
  String get scanMakingPdf => 'Создаём PDF…';

  @override
  String get scanPdfSaved => 'PDF сохранён';

  @override
  String get scanNoPages =>
      'Страниц пока нет. Сфотографируйте или выберите фото страниц.';

  @override
  String get scanTakePhotos => 'Сделать фото';

  @override
  String get scanPdfPaper => 'Бумага';

  @override
  String get scanPaperLetter => 'Letter';

  @override
  String get scanPaperFit => 'По размеру изображения';

  @override
  String get scanPdfMargin => 'Поле';

  @override
  String get scanMarginNone => 'Не задан';

  @override
  String scanMarginMm(int mm) {
    return '$mm мм';
  }

  @override
  String get scanPdfQuality => 'Качество';

  @override
  String get scanQualitySmall => 'Мелкий';

  @override
  String get scanQualityStandard => 'Стандартное';

  @override
  String get scanQualityHigh => 'Высокое';

  @override
  String get scanRemove => 'Удалить скан';

  @override
  String get scanOpenHint => 'Открывает скан для изменения';

  @override
  String get scanFromGallery => 'Из галереи';

  @override
  String get settingsServer => 'Сервер';

  @override
  String get settingsServerAddresses => 'Адреса';

  @override
  String settingsServerAddressInUse(String address) {
    return 'Используется: $address';
  }

  @override
  String get serverAddressesTitle => 'Адреса сервера';

  @override
  String get serverAddressesOrder => 'Проверяются в этом порядке';

  @override
  String get serverAddressesHelp =>
      'Добавьте другие адреса того же сервера, например домашний и адрес через VPN для поездок. Приложение пробует их по порядку и использует первый ответивший. Ваши заметки и аккаунт одинаковы на любом адресе.';

  @override
  String get serverAddressesMain => 'Основной адрес';

  @override
  String get serverAddressesInUse => 'Используется';

  @override
  String get serverAddressesMainInUse => 'Основной адрес · используется';

  @override
  String serverAddressesMoveUp(String address) {
    return 'Переместить $address выше';
  }

  @override
  String serverAddressesMoveDown(String address) {
    return 'Переместить $address ниже';
  }

  @override
  String serverAddressesRemove(String address) {
    return 'Удалить $address';
  }

  @override
  String get serverAddressesAdd => 'Добавить адрес';

  @override
  String get serverAddressesAddHint => 'http://192.168.1.20:3000';

  @override
  String get serverAddressesAlreadyAdded => 'Этот адрес уже есть в списке';

  @override
  String get serverAddressesCheck => 'Проверить адреса сейчас';

  @override
  String get serverAddressesChecking => 'Проверка…';

  @override
  String serverAddressesUsing(String address) {
    return 'Используется $address';
  }

  @override
  String serverAddressesNoneAnswered(String address) {
    return 'Ни один адрес не ответил. По-прежнему используется $address';
  }

  @override
  String get serverAddressesNone => 'Сервер не подключён.';

  @override
  String get regularServerCrumb => 'Обычный сервер Anchor';

  @override
  String get regularServerCrumbLabel =>
      'Обычный сервер Anchor: некоторые функции Anchor+ отключены. Показать, какие';

  @override
  String get regularServerTitle => 'Обычный сервер Anchor';

  @override
  String regularServerTitleHost(String host) {
    return '$host: обычный сервер Anchor';
  }

  @override
  String get regularServerMessage =>
      'Заметки, теги, напоминания, общий доступ для людей и резервные копии работают как обычно. Собственным функциям Anchor+ нужен сервер Anchor+, поэтому они отключены: блокировка, заморозка и копирование заметок, совместное редактирование в реальном времени, живые изображения, публичные ссылки, поиск по изображениям, устройства с выполненным входом и перетаскивание заметок в свой порядок.';

  @override
  String get regularServerConnect => 'Подключить';

  @override
  String magicLoginNeedsPlus(String host) {
    return '$host: это обычный сервер Anchor, который не поддерживает вход по коду. Войдите с паролем.';
  }

  @override
  String get nativeNewNote => 'Новая заметка';

  @override
  String get nativeNewChecklist => 'Новый список задач';

  @override
  String get nativeLiveChannel => 'Живые изображения';

  @override
  String get nativeLiveTransmitting => 'Идёт трансляция';

  @override
  String get nativeLiveTransmittingText =>
      'Заметка показывает вашу камеру в реальном времени.';

  @override
  String get nativeLiveStop => 'Остановить трансляцию';

  @override
  String get nativeRecordingChannel => 'Голосовые записи';

  @override
  String get nativeRecordingTitle => 'Запись аудио';

  @override
  String get nativeRecordingText =>
      'Откройте Anchor+, чтобы остановить запись.';

  @override
  String get nativeMusicUse =>
      'Anchor+ использует музыкальную библиотеку для добавления аудиофайлов в заметки.';

  @override
  String get nativeCameraUse =>
      'Anchor+ использует камеру для съёмки фотографий для заметок и профиля.';

  @override
  String get nativeFaceIdUse =>
      'Anchor+ использует Face ID, чтобы открывать заблокированные им заметки.';

  @override
  String get nativeLocalNetworkUse =>
      'Anchor+ подключается к вашему серверу, если он находится в локальной сети.';

  @override
  String get nativeMicrophoneUse =>
      'Anchor+ использует микрофон для записи голосовых заметок.';

  @override
  String get nativePhotoLibraryAddUse =>
      'Anchor+ сохраняет изображения из заметок в медиатеку.';

  @override
  String get nativePhotoLibraryUse =>
      'Anchor+ использует медиатеку, чтобы добавлять изображения в заметки и выбирать фото профиля.';

  @override
  String get authLastAdmin =>
      'Вы единственный администратор на этом сервере. Сначала назначьте другого администратора.';

  @override
  String get deleteAccountTitle => 'Удалить учётную запись';

  @override
  String get deleteAccountWarning => 'Это действие нельзя отменить.';

  @override
  String get deleteAccountMessage =>
      'Ваш аккаунт, заметки, теги, вложения и напоминания будут навсегда удалены с этого сервера, а на всех устройствах будет выполнен выход. Заметки, которыми вы поделились, и их публичные ссылки перестанут работать у всех. Изображения и файлы, добавленные вами в чужие заметки, останутся в этих заметках.';

  @override
  String get deleteAccountExport =>
      'Чтобы сохранить копию заметок, сначала экспортируйте их через настройки в веб-приложении.';

  @override
  String get deleteAccountPasswordHelp => 'Введите пароль для подтверждения.';

  @override
  String get deleteAccountConfirm => 'Удалить учётную запись';

  @override
  String get deleteAccountDeleting => 'Удаление…';

  @override
  String get deleteAccountDone => 'Учётная запись удалена';

  @override
  String get deleteAccountOffline =>
      'Нет подключения к интернету. Подключитесь, чтобы удалить учётную запись.';

  @override
  String get deleteAccountDialogTitle => 'Удалить учётную запись?';

  @override
  String get deleteAccountDialogMessage =>
      'Ваша учётная запись и заметки будут безвозвратно удалены с этого сервера.';

  @override
  String get settingsDeleteAccount => 'Удалить учётную запись';

  @override
  String get widgetNotesName => 'Заметки';

  @override
  String get widgetNotesDescription =>
      'Заметки в виде карточек: все, закреплённые или с выбранным тегом.';

  @override
  String get widgetNoteName => 'Заметка';

  @override
  String get widgetNoteDescription =>
      'Одна заметка на главном экране. Задачи можно отмечать прямо в виджете.';

  @override
  String get widgetCaptureName => 'Быстрое создание';

  @override
  String get widgetCaptureDescription =>
      'Создавайте заметки и списки задач, фотографируйте или записывайте голосовые заметки одним касанием.';

  @override
  String get widgetRemindersName => 'Напоминания';

  @override
  String get widgetRemindersDescription =>
      'Ближайшие напоминания в цветах соответствующих заметок.';

  @override
  String get widgetCaptureNote => 'Заметка';

  @override
  String get widgetCapturePhoto => 'Фото';

  @override
  String get widgetCaptureVoice => 'Голос';

  @override
  String widgetItemsLeft(int count) {
    return 'Осталось: $count';
  }

  @override
  String widgetItemsChecked(int count) {
    return 'Отмечено: $count';
  }

  @override
  String widgetMore(int count) {
    return 'Ещё: $count';
  }

  @override
  String get widgetSignedOut => 'Войдите, чтобы увидеть свои заметки';

  @override
  String get widgetEmpty => 'Заметок пока нет';

  @override
  String get widgetEmptyHint => 'Нажмите +, чтобы создать первую заметку.';

  @override
  String get widgetNoteGone => 'Эта заметка недоступна';

  @override
  String get widgetPickAnotherIos =>
      'Нажмите и удерживайте, чтобы выбрать другую заметку.';

  @override
  String get widgetPickAnother => 'Нажмите, чтобы выбрать другую заметку.';

  @override
  String get widgetViewOnly => 'Только просмотр';

  @override
  String get widgetNoReminders => 'Нет предстоящих напоминаний';

  @override
  String get widgetAddItem => 'Добавить пункт';

  @override
  String get widgetShow => 'Показывать';

  @override
  String get widgetShowAll => 'Все заметки';

  @override
  String get widgetShowPinned => 'Закреплённые заметки';

  @override
  String get widgetShowTag => 'Заметки с тегом';

  @override
  String get widgetTag => 'Тег';

  @override
  String get widgetChooseNotes => 'Выберите, что показывать в виджете';

  @override
  String get widgetChooseNote => 'Выберите заметку';

  @override
  String get widgetTickItem => 'Отметить пункт как выполненный';

  @override
  String get widgetNewChecklist => 'Новый список задач';

  @override
  String get widgetRecordVoiceNote => 'Записать голосовую заметку';

  @override
  String get widgetSetupNoteHint => 'Она появится на главном экране.';

  @override
  String get widgetSetupNotesTitle => 'Виджет «Заметки»';

  @override
  String get widgetShowAllHint => 'В том же порядке, что и в вашем списке';

  @override
  String get widgetShowPinnedHint => 'Только закреплённые заметки';

  @override
  String get widgetShowTagHint => 'Только заметки с этим тегом';

  @override
  String get widgetNoTags => 'У вас пока нет тегов.';

  @override
  String get widgetNotLoaded => 'Здесь появятся ваши заметки';

  @override
  String get widgetNoPinned => 'Нет закреплённых заметок';

  @override
  String get widgetNoPinnedHint =>
      'Закрепите заметку, чтобы она появилась здесь.';

  @override
  String get widgetNoTagged => 'Нет заметок с этим тегом';

  @override
  String get widgetChecked => 'Отмечено';

  @override
  String get widgetNotChecked => 'Не отмечено';
}
