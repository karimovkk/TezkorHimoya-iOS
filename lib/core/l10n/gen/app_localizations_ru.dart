// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get accountClosureSheetTitle => 'Удалить аккаунт?';

  @override
  String accountClosureSheetLead(int days) {
    return 'Данные аккаунта будут полностью удалены в течение $days дней. За это время вы можете отменить удаление и восстановить аккаунт.';
  }

  @override
  String get accountClosureRemoved =>
      'Удаляются имя, номер телефона, сообщения в чатах и файлы.';

  @override
  String get accountClosureKept =>
      'Записи о платежах и заказах сохраняются по требованию закона.';

  @override
  String get accountClosureActive =>
      'Активные заказы, подписки и платежи нужно сначала завершить.';

  @override
  String get accountClosureSignOutNote =>
      'После запроса вы выйдете из аккаунта. Чтобы отменить удаление, войдите снова.';

  @override
  String get accountClosureAfterDeadline =>
      'По истечении срока войти в аккаунт или восстановить его будет невозможно.';

  @override
  String get accountClosureSendCode => 'Получить код подтверждения';

  @override
  String accountClosureCodeSent(String method) {
    return 'Код отправлен через $method. Введите его, чтобы подтвердить удаление.';
  }

  @override
  String get accountClosureCodeSentPlain =>
      'Код отправлен. Введите его, чтобы подтвердить удаление.';

  @override
  String get accountClosureMethodBot => 'Telegram-бот Tezkor Himoya';

  @override
  String get accountClosureMethodSms => 'SMS';

  @override
  String get accountClosureMethodGateway => 'Telegram Verification Codes';

  @override
  String get accountClosureCodeBlocked =>
      'Код устарел или введён неверно слишком много раз. Получите новый код.';

  @override
  String get accountClosureCodeStale =>
      'Подтверждение устарело. Получите новый код.';

  @override
  String get accountClosureCancelExpired =>
      'Срок отмены истёк. Аккаунт удаляется.';

  @override
  String get accountClosureConsent =>
      'Я прочитал(а) это и согласен(на) на удаление аккаунта';

  @override
  String get accountClosureConsentNeeded =>
      'Отметьте согласие, чтобы продолжить';

  @override
  String get accountClosureConfirm => 'Удалить аккаунт';

  @override
  String get accountClosureStepTerms => 'Условия';

  @override
  String get accountClosureStepCode => 'Подтверждение';

  @override
  String get accountClosureBlockedTitle => 'Сначала завершите следующее';

  @override
  String get accountClosureBlockedLead =>
      'После этого аккаунт можно будет удалить.';

  @override
  String get accountClosureKindActiveOrder => 'Активный заказ';

  @override
  String get accountClosureKindActiveCase => 'Активное дело';

  @override
  String get accountClosureKindActiveDocumentRequest => 'Запрос документа';

  @override
  String get accountClosureKindActiveCall => 'Текущий звонок';

  @override
  String get accountClosureKindActiveSubscription => 'Активная подписка';

  @override
  String get accountClosureKindOpenPayment => 'Незавершённый платёж';

  @override
  String get accountClosureKindFinancialObligation => 'Незавершённые расчёты';

  @override
  String get accountClosureKindOther => 'Незавершённое дело';

  @override
  String accountClosureSubEnds(String date) {
    return 'Активна до $date';
  }

  @override
  String get accountClosureAutoRenewOn => 'Продлевается автоматически';

  @override
  String get accountClosureAutoRenewOff => 'Автопродление отключено';

  @override
  String get accountClosureAutoRenewAction => 'Отключить автопродление';

  @override
  String get accountClosureAutoRenewTitle => 'Отключить автопродление?';

  @override
  String get accountClosureAutoRenewLead =>
      'Подписка работает до конца текущего периода. Оплата не возвращается. После окончания периода аккаунт можно будет удалить.';

  @override
  String get accountClosureAutoRenewDone => 'Автопродление отключено';

  @override
  String get accountClosureDoneTitle => 'Аккаунт отправлен на удаление';

  @override
  String accountClosureDoneText(String date) {
    return 'Данные будут полностью удалены $date. До этой даты вы можете войти в аккаунт и отменить удаление.';
  }

  @override
  String get accountClosureDoneTextPlain =>
      'До назначенной даты вы можете войти в аккаунт и отменить удаление.';

  @override
  String get accountClosureDoneButton => 'Понятно';

  @override
  String get accountClosureStatusTitle => 'Аккаунт удаляется';

  @override
  String accountClosureStatusText(String date) {
    return 'Данные будут полностью удалены $date. До этой даты вы можете отменить удаление и восстановить аккаунт.';
  }

  @override
  String get accountClosureStatusTextPlain =>
      'Вы можете отменить удаление и восстановить аккаунт.';

  @override
  String get accountClosureHoldTitle => 'Удаление приостановлено';

  @override
  String get accountClosureHoldText =>
      'При финальной проверке нашлись незавершённые дела. Завершите их или отмените удаление.';

  @override
  String get accountClosureCancel => 'Отменить удаление';

  @override
  String get accountClosureCancelProcess => 'Отменяем удаление.';

  @override
  String get accountClosureCancelDoneTitle => 'Аккаунт восстановлен';

  @override
  String get accountClosureCancelDoneText => 'Чтобы продолжить, войдите снова.';

  @override
  String get accountClosureCancelledNotice =>
      'Удаление отменено. Войдите в аккаунт снова.';

  @override
  String get accountClosureCannotCancel => 'Удаление больше нельзя отменить.';

  @override
  String get accountClosureCompletedTitle => 'Аккаунт удалён';

  @override
  String get accountClosureCompletedText =>
      'В этот аккаунт больше нельзя войти.';

  @override
  String get accountClosureMissingTitle => 'Запрос не найден';

  @override
  String get accountClosureMissingText => 'Войдите в аккаунт снова.';

  @override
  String get accountClosureSignOut => 'Выйти';

  @override
  String get activityJournalTitle => 'Журнал действий';

  @override
  String get activityJournalLead =>
      'Каждое действие в аккаунте: кто, когда, с какого устройства и что изменилось.';

  @override
  String get activityJournalExport => 'Скачать Excel';

  @override
  String get activityJournalEmpty => 'Записей пока нет';

  @override
  String get activityJournalMore => 'Показать ещё';

  @override
  String get activityHistoryTitle => 'История';

  @override
  String get activityHistoryOpen => 'История';

  @override
  String get activityHistoryAll => 'Полная история';

  @override
  String get agentTitle => 'ИИ-помощник';

  @override
  String get agentHubLead =>
      'Следит за вашими делами и напоминает о важном. Действия, которые увидит клиент, и другие важные шаги выполняет только с вашего согласия.';

  @override
  String get agentVoiceStart => 'Поговорить голосом';

  @override
  String get agentApprovals => 'Нужно подтвердить';

  @override
  String get agentApprovalsNone => 'Сейчас нечего подтверждать';

  @override
  String get agentStatus => 'Сводка';

  @override
  String get agentAwaitingPay => 'Ждут оплаты от клиента';

  @override
  String agentAwaitingPayValue(int count, String amount) {
    return '$count · $amount';
  }

  @override
  String get agentRatingNow => 'Ваш рейтинг';

  @override
  String get agentReminders => 'Напоминания';

  @override
  String get agentAdvice => 'Как повысить рейтинг';

  @override
  String get agentAdviceRisks => 'Может понизить рейтинг';

  @override
  String agentAdviceGain(String delta) {
    return '+$delta балла';
  }

  @override
  String get agentCalls => 'Звонки помощника';

  @override
  String get agentCallsEmpty => 'Помощник ещё не звонил';

  @override
  String get agentSettings => 'Настройки';

  @override
  String get agentCallsEnabled => 'Помощник может звонить';

  @override
  String get agentCallsEnabledNote =>
      'Звонит через приложение, если есть новый заказ, подтверждение или напоминание';

  @override
  String get agentQuiet => 'Тихие часы';

  @override
  String get agentQuietNote =>
      'В это время помощник не звонит, а брифинг ждёт окончания тихих часов';

  @override
  String get agentQuietStart => 'Начало';

  @override
  String get agentQuietEnd => 'Конец';

  @override
  String agentTimeRange(String start, String end) {
    return '$start – $end';
  }

  @override
  String get agentBriefing => 'Утренний брифинг';

  @override
  String get agentBriefingNote =>
      'Каждый день коротко о новых заказах, сроках, подтверждениях, задачах и напоминаниях';

  @override
  String get agentBriefingTime => 'Время брифинга';

  @override
  String get agentBriefingVoice => 'Озвучивать брифинг';

  @override
  String get agentLang => 'Язык помощника';

  @override
  String get agentLangUz => 'Узбекский';

  @override
  String get agentLangRu => 'Русский';

  @override
  String get agentTraining => 'Помогать улучшать ИИ';

  @override
  String get agentTrainingNote =>
      'Необязательно. Можно отключить в любой момент.';

  @override
  String get agentTrainingText =>
      'С дня включения ваши рабочие сессии с ИИ-помощником используются для повышения его качества. Имена, телефоны, адреса и номера документов скрываются автоматически, но не полагайтесь только на это при работе с конфиденциальными данными. Данные готовят только сотрудники Tezkor Himoya, другим клиентам они не передаются. Если отключить, новые данные больше не попадут в обучение.';

  @override
  String agentTrainingSince(String date) {
    return 'Включено с $date';
  }

  @override
  String get agentSaved => 'Сохранено';

  @override
  String get agentApprovalTitle => 'Подтверждение действия';

  @override
  String get agentApprovalRiskExternal => 'Это действие увидит клиент';

  @override
  String get agentApprovalRiskDraft => 'Это действие меняет только ваши данные';

  @override
  String get agentApprovalContent => 'Текст';

  @override
  String get agentApprovalDetails => 'Подробности';

  @override
  String agentApprovalUntil(String time) {
    return 'Можно подтвердить до $time';
  }

  @override
  String get agentApprovalExpired => 'Срок подтверждения истёк';

  @override
  String get agentApprove => 'Подтвердить';

  @override
  String get agentReject => 'Отклонить';

  @override
  String get agentRejectTitle => 'Отклонить действие?';

  @override
  String get agentRejectText => 'Помощник не будет его выполнять.';

  @override
  String get agentApprovalExecuted => 'Выполнено';

  @override
  String get agentApprovalRejected => 'Отклонено';

  @override
  String get agentApprovalFailed =>
      'Подтверждено, но не выполнено. Попросите помощника ещё раз.';

  @override
  String get agentApprovalChanged =>
      'Данные изменились. Проверьте обновлённую версию.';

  @override
  String get agentApprovalDecided => 'Это действие уже рассмотрено';

  @override
  String get agentActionSaveDraft => 'Сохранить черновик';

  @override
  String get agentActionConfirmDraft => 'Утвердить черновик документа';

  @override
  String get agentActionClientMessage => 'Отправить сообщение клиенту';

  @override
  String get agentActionTask => 'Создать задачу';

  @override
  String get agentActionTaskStatus => 'Изменить статус задачи';

  @override
  String get agentActionReminder => 'Поставить напоминание';

  @override
  String get agentActionOther => 'Действие помощника';

  @override
  String get agentVoiceTitle => 'Голосовой помощник';

  @override
  String get agentVoiceConnecting => 'Подключение';

  @override
  String get agentVoiceReconnecting => 'Восстанавливаем связь';

  @override
  String get agentVoiceListening => 'Слушаю';

  @override
  String get agentVoiceThinking => 'Думаю';

  @override
  String get agentVoiceSpeaking => 'Говорю';

  @override
  String get agentVoiceAwaiting => 'Жду вашего ответа';

  @override
  String get agentVoiceHint =>
      'Задайте вопрос. Например: «Какие у меня дела на сегодня?»';

  @override
  String get agentVoiceEnd => 'Завершить';

  @override
  String get agentVoiceMute => 'Без звука';

  @override
  String get agentVoiceUnmute => 'Включить';

  @override
  String get agentVoiceInterrupt => 'Остановить';

  @override
  String get agentVoiceBriefing => 'Прослушать брифинг';

  @override
  String get agentVoiceMicDenied =>
      'Разрешите доступ к микрофону, чтобы говорить';

  @override
  String get agentVoiceOpenSettings => 'Открыть настройки';

  @override
  String get agentVoiceOpenApproval => 'Подтвердить в приложении';

  @override
  String get agentVoiceAppConfirm =>
      'Это важное действие. Подтвердите его в приложении.';

  @override
  String get agentVoiceOrderConfirm => 'Примите заказ в приложении';

  @override
  String get agentVoiceOpenOrder => 'Открыть заказ';

  @override
  String get agentVoiceClosed => 'Разговор завершён';

  @override
  String get agentVoiceRestart => 'Начать заново';

  @override
  String get agentVoiceBusy => 'Помощник сейчас занят. Попробуйте чуть позже.';

  @override
  String get agentVoiceAlready =>
      'Другой голосовой разговор ещё открыт. Закройте его и начните заново.';

  @override
  String get agentVoiceCallGone => 'Этот звонок больше не активен';

  @override
  String get agentVoiceSummary => 'Итог звонка';

  @override
  String get agentVoiceYou => 'Вы';

  @override
  String get agentRingTitle => 'Звонит ИИ-помощник';

  @override
  String get agentRingOrder => 'Новый заказ';

  @override
  String get agentRingApproval => 'Запрос подтверждения';

  @override
  String get agentRingReminder => 'Напоминание';

  @override
  String get agentRingBriefing => 'Утренний брифинг';

  @override
  String get agentRingAnswer => 'Ответить';

  @override
  String get agentRingDecline => 'Отклонить';

  @override
  String get agentCallRinging => 'Звонит';

  @override
  String get agentCallAnswered => 'Отвечен';

  @override
  String get agentCallCompleted => 'Завершён';

  @override
  String get agentCallMissed => 'Пропущен';

  @override
  String get agentCallDeclined => 'Отклонён';

  @override
  String get agentCallCancelled => 'Отменён';

  @override
  String get agentUpdateAction => 'Статус клиенту';

  @override
  String get agentUpdateTitle => 'Сообщение клиенту о статусе';

  @override
  String get agentUpdateLead =>
      'Сообщение составляется из данных заказа. Проверьте, при необходимости отредактируйте и отправьте.';

  @override
  String get agentUpdateTone => 'Тон';

  @override
  String get agentToneNeutral => 'Обычный';

  @override
  String get agentToneWarm => 'Дружелюбный';

  @override
  String get agentToneFormal => 'Официальный';

  @override
  String get agentToneBrief => 'Краткий';

  @override
  String get agentUpdateLanguage => 'Язык сообщения';

  @override
  String get agentUpdateNextStep => 'Добавить следующий шаг';

  @override
  String get agentUpdatePrepare => 'Подготовить сообщение';

  @override
  String get agentUpdateText => 'Текст сообщения';

  @override
  String get agentUpdateSend => 'Отправить в чат';

  @override
  String get agentUpdateSent => 'Сообщение отправлено в чат';

  @override
  String get agentUpdateStale =>
      'Статус заказа изменился. Подготовьте сообщение заново.';

  @override
  String get agentUpdateNotSent =>
      'Сообщение не отправлено. Попробуйте отправить ещё раз.';

  @override
  String get agentUpdateStillSending =>
      'Сообщение ещё отправляется. Проверьте чат чуть позже.';

  @override
  String get agentUpdateNoChat => 'Чат с клиентом ещё не открыт';

  @override
  String agentUpdateUntil(String time) {
    return 'Черновик хранится до $time';
  }

  @override
  String get agentUpdateTooShort => 'Напишите не менее 10 символов';

  @override
  String agentEntryPending(int count) {
    return 'Ждут подтверждения: $count';
  }

  @override
  String get agentEntryVoice => 'Голосовой разговор';

  @override
  String get agentEntryApprovals => 'подтверждения';

  @override
  String get agentEntrySettings => 'настройки';

  @override
  String agentEntryJoin(String first, String last) {
    return '$first и $last';
  }

  @override
  String get agentCopilotTitle => 'AI-помощник для адвоката';

  @override
  String get agentCopilotLead =>
      'Адвокат хочет получать подсказки ИИ-помощника во время разговора. Звук не записывается. Текст разговора видит только адвокат. Если адвокат подтвердит, итог разговора сохранится в материалах дела, и в нём могут быть приведены ваши слова. Если вы не согласны, помощник работать не будет.';

  @override
  String get agentCopilotYes => 'Согласен';

  @override
  String get agentCopilotNo => 'Не согласен';

  @override
  String get agentCopilotFailed => 'Ответ не отправлен. Попробуйте ещё раз.';

  @override
  String get agentVoiceInterrupted =>
      'Разговор прерван. Чтобы продолжить, начните заново.';

  @override
  String get agentVoiceInCall =>
      'Сейчас идёт звонок. Начните заново, когда он закончится.';

  @override
  String get agentVoiceLost =>
      'Связь прервалась. Проверьте интернет и начните заново.';

  @override
  String get agentVoiceMicFailed => 'Микрофон не сработал. Попробуйте ещё раз.';

  @override
  String get agentVoiceFailed =>
      'Не удалось подключиться. Попробуйте чуть позже.';

  @override
  String get agentVoiceOff =>
      'Помощник временно недоступен. Попробуйте чуть позже.';

  @override
  String get agentVoiceLimit =>
      'Лимит запросов на сегодня исчерпан. Попробуйте завтра.';

  @override
  String get agentVoiceMissed => 'Не расслышал. Повторите, пожалуйста.';

  @override
  String get agentVoiceBriefingLead =>
      'Коротко о делах, сроках и подтверждениях на сегодня';

  @override
  String agentVoiceMorePending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ещё $count действия ждут подтверждения',
      many: 'Ещё $count действий ждут подтверждения',
      few: 'Ещё $count действия ждут подтверждения',
      one: 'Ещё $count действие ждёт подтверждения',
    );
    return '$_temp0';
  }

  @override
  String get agentVoiceOpenApprovals => 'Открыть подтверждения';

  @override
  String get agentApprovalKind => 'Тип';

  @override
  String get agentApprovalLinked => 'Относится к';

  @override
  String get agentApprovalNote => 'Комментарий';

  @override
  String get agentApprovalEntityOrder => 'Заказ';

  @override
  String get agentApprovalEntityCase => 'Дело';

  @override
  String get agentApprovalMessage => 'Сообщение клиенту';

  @override
  String get agentApprovalMessageUnreadable =>
      'Не удалось загрузить текст сообщения, поэтому его нельзя подтвердить. Попробуйте ещё раз или отклоните.';

  @override
  String get agentApprovalMessageChanged =>
      'Текст сообщения изменился. Подготовьте новое сообщение.';

  @override
  String get agentApprovalMessageSent => 'Это сообщение уже отправлено';

  @override
  String get agentApprovalFailedStale =>
      'Сообщение устарело: статус заказа изменился.';

  @override
  String get agentApprovalFailedContact =>
      'В сообщении есть номер телефона или ссылка. Такое сообщение не отправляется.';

  @override
  String get agentArtifactDraft => 'Черновик';

  @override
  String get agentArtifactNote => 'Заметка';

  @override
  String get agentArtifactPlan => 'План работы';

  @override
  String get agentArtifactTimeline => 'Хронология событий';

  @override
  String get agentArtifactEvidence => 'Карта доказательств';

  @override
  String get agentArtifactMeeting => 'Итоги встречи';

  @override
  String get agentArtifactReply => 'Черновик ответа клиенту';

  @override
  String get agentArtifactComplaint => 'Черновик жалобы';

  @override
  String get agentArtifactDocument => 'Черновик документа';

  @override
  String get agentArtifactHandoff => 'Записка о передаче дела';

  @override
  String get agentBriefingVoiceNote => 'Брифинг придёт звонком помощника';

  @override
  String agentBriefingDelayed(String time) {
    return 'Из-за тихих часов брифинг придёт в $time';
  }

  @override
  String get agentBriefingNever =>
      'Это время попадает в тихие часы, брифинг не придёт. Выберите другое время.';

  @override
  String get agentBriefingToday => 'Брифинг на сегодня';

  @override
  String get agentBriefingListen => 'Прослушать';

  @override
  String agentTrainingOff(String date) {
    return 'Отключено $date';
  }

  @override
  String get agentChatHints =>
      'Спросите о задачах, заказах или сроках\nСпросите о задачах или сроках\nСпросите помощника';

  @override
  String get agentChatReplyHints => 'Напишите ответ\nВаш ответ';

  @override
  String get agentChatGreeting => 'С чего начнём?';

  @override
  String get agentChatLead =>
      'Спросите о делах на сегодня, статусе заказов и процессуальных сроках.';

  @override
  String get agentChatPromptToday => 'Что мне нужно сделать сегодня?';

  @override
  String get agentChatPromptOrders => 'Каков статус моих активных заказов?';

  @override
  String get agentChatPromptAppeal =>
      'Если решение вынесено 2 декабря, когда истекает срок апелляции?';

  @override
  String get agentChatThinking => 'Готовлю ответ…';

  @override
  String get agentChatElapsed => 'Прошло времени';

  @override
  String get agentChatStop => 'Остановить';

  @override
  String get agentChatStopped => 'Остановлено.';

  @override
  String get agentChatTimeout => 'Ответ не пришёл. Попробуйте ещё раз.';

  @override
  String get agentChatRate =>
      'Вопросы отправлены слишком быстро. Попробуйте чуть позже.';

  @override
  String get agentChatFailed =>
      'Помощник не смог выполнить запрос. Попробуйте ещё раз.';

  @override
  String get agentChatRunLimit =>
      'Помощник не успел подготовить полный ответ. Задайте вопрос короче.';

  @override
  String get agentChatApproval =>
      'Это действие ждёт вашего подтверждения. После него помощник продолжит.';

  @override
  String get agentChatApprovalOpen => 'Посмотреть подтверждение';

  @override
  String get agentChatQuestion => 'Помощник просит уточнить.';

  @override
  String get agentChatAnswerBelow => 'Напишите ответ ниже.';

  @override
  String get agentChatClientWait => 'Помощник ждёт ответа клиента.';

  @override
  String get agentChatPending => 'Ответ ещё готовится.';

  @override
  String get agentChatCheck => 'Проверить';

  @override
  String get agentChatOpenItems => 'Открытые вопросы';

  @override
  String get agentChatNew => 'Новый разговор';

  @override
  String get agentEntryTalk => 'текстовый и голосовой разговор';

  @override
  String get agentEntryChat => 'Текстовый разговор';

  @override
  String get agentWindowOpen => 'Открыть AI-помощника';

  @override
  String get agentWindowClose => 'Свернуть';

  @override
  String get agentWindowReady => 'Готов';

  @override
  String get agentWindowActing => 'Открываю экран…';

  @override
  String get agentWindowGreeting => 'Что открыть?';

  @override
  String get agentWindowLead =>
      'Скажите или напишите: заказ, клиент, файл или задача. Открою и покажу нужное место.';

  @override
  String get agentWindowHints =>
      'Скажите или напишите, что открыть\nЧто открыть?\nСпросите';

  @override
  String get agentWindowPromptOrders => 'Покажи сегодняшние заказы';

  @override
  String get agentWindowPromptPlan => 'Покажи мой план на сегодня';

  @override
  String get agentWindowPromptTask => 'Помоги добавить новую задачу';

  @override
  String get agentWindowKeyboard => 'Написать';

  @override
  String get agentWindowVoiceLead => 'Говорите, я открою';

  @override
  String get agentWindowVoiceHint => 'Например: «Покажи сегодняшние заказы»';

  @override
  String get agentCardOpen => 'Открыть';

  @override
  String get agentCardOrderNew => 'Новый';

  @override
  String get agentCardOrderActive => 'В работе';

  @override
  String get agentCardOrderDone => 'Завершён';

  @override
  String get agentCardOrderCancelled => 'Отменён';

  @override
  String get agentCardPaid => 'Оплачен';

  @override
  String get agentCardUnpaid => 'Не оплачен';

  @override
  String get agentCardPayPending => 'Ожидает оплаты';

  @override
  String agentCardActiveOrders(int count) {
    return 'Активных заказов: $count';
  }

  @override
  String get agentCardNoActive => 'Нет активных заказов';

  @override
  String agentCardDue(String date) {
    return 'Срок: $date';
  }

  @override
  String get agentCardPriorityLow => 'Низкий';

  @override
  String get agentCardPriorityNormal => 'Средний';

  @override
  String get agentCardPriorityHigh => 'Высокий';

  @override
  String get agentCardPriorityUrgent => 'Срочно';

  @override
  String get agentCardTaskDone => 'Выполнена';

  @override
  String get agentResultsTitle => 'Найдено';

  @override
  String agentResultsShown(int shown, int total) {
    return '$shown из $total';
  }

  @override
  String get agentResultsTasks => 'Задачи';

  @override
  String get agentResultsEvents => 'Календарь';

  @override
  String get agentResultsOrders => 'Заказы';

  @override
  String get agentResultsFiles => 'Файлы';

  @override
  String get agentResultsClients => 'Клиенты';

  @override
  String get agentUiNotFound => 'На экране не найдено';

  @override
  String get agentUiNoteScreen =>
      'Не удалось открыть этот экран. Результат здесь.';

  @override
  String get agentUiNoteTarget => 'На экране не найдено. Результат здесь.';

  @override
  String get agentUiNoteForm => 'Не удалось открыть форму.';

  @override
  String get agentPrefillBanner => 'Агент подготовил — проверьте и сохраните';

  @override
  String get agentPrefillSend =>
      'Агент подготовил сообщение — проверьте и отправьте';

  @override
  String get agentPrefillPickChat =>
      'Агент подготовил сообщение. Выберите чат — текст появится в поле ввода.';

  @override
  String get agentTourNext => 'Далее';

  @override
  String get agentTourBack => 'Назад';

  @override
  String get agentTourDone => 'Понятно';

  @override
  String get agentTourClose => 'Закрыть';

  @override
  String agentTourStep(int index, int total) {
    return '$index / $total';
  }

  @override
  String get agentPeekOpen => 'Открыть ответ';

  @override
  String get agentFilterToday => 'Сегодня';

  @override
  String get agentFilterYesterday => 'Вчера';

  @override
  String get agentFilterTomorrow => 'Завтра';

  @override
  String get agentFilterThisWeek => 'Эта неделя';

  @override
  String get agentFilterLastWeek => 'Прошлая неделя';

  @override
  String get agentFilterNextWeek => 'Следующая неделя';

  @override
  String get agentFilterThisMonth => 'Этот месяц';

  @override
  String get agentFilterLastMonth => 'Прошлый месяц';

  @override
  String get agentFilterMonthToDate => 'С начала месяца';

  @override
  String agentFilterRange(String from, String to) {
    return '$from – $to';
  }

  @override
  String get agentFilterRemove => 'Убрать фильтр';

  @override
  String get agentFileTypePdf => 'PDF';

  @override
  String get agentFileTypeDoc => 'Текстовые документы';

  @override
  String get agentFileTypeSheet => 'Таблицы';

  @override
  String get agentFileTypeImage => 'Изображения';

  @override
  String get agentFileTypeAudio => 'Аудио';

  @override
  String get agentFileTypeVideo => 'Видео';

  @override
  String get agentFileTypeArchive => 'Архивы';

  @override
  String get agentFileTypeOther => 'Другие файлы';

  @override
  String get agentFilterClient => 'Клиент';

  @override
  String agentDocPage(int page) {
    return 'AI-помощник показал: страница $page';
  }

  @override
  String get agentFilterEmpty => 'По фильтру ничего не найдено';

  @override
  String get agentFilterEmptyText => 'Уберите фильтр, чтобы увидеть всё.';

  @override
  String get agentFilterShowAll => 'Показать всё';

  @override
  String agentFilterDue(String range) {
    return 'Срок: $range';
  }

  @override
  String get agentTalkGreeting => 'Чем могу помочь?';

  @override
  String get agentTalkLead => 'Например: «Открой сегодняшние заказы»';

  @override
  String get agentTalkHint => 'Удерживайте и говорите';

  @override
  String get agentTalkListening => 'Говорите…';

  @override
  String get agentTalkRelease => 'Отпустите — и я выполню';

  @override
  String get agentTalkFinishing => 'Распознаю…';

  @override
  String get agentTalkBusy => 'Выполняю…';

  @override
  String get agentTalkNotHeard =>
      'Не расслышал. Удерживайте и скажите ещё раз.';

  @override
  String get agentTalkHold => 'Говорите, не отпуская кнопку.';

  @override
  String get agentTalkButton => 'Удерживайте, чтобы говорить';

  @override
  String get aiTitle => 'Искусственный интеллект';

  @override
  String get aiNewChat => 'Новый чат';

  @override
  String get aiChatsTitle => 'Чаты';

  @override
  String get aiNoChats => 'Пока нет чатов';

  @override
  String get aiNoChatsHint =>
      'Напишите правовой вопрос. TH AI ответит со ссылками на закон.';

  @override
  String get aiGroupToday => 'Сегодня';

  @override
  String get aiGroupYesterday => 'Вчера';

  @override
  String get aiGroupWeek => 'На этой неделе';

  @override
  String get aiGroupOlder => 'Ранее';

  @override
  String get aiPlans => 'Тарифы';

  @override
  String get aiEmptyTitle => 'Чем могу помочь?';

  @override
  String get aiEmptyText =>
      'Спросите о своей ситуации, документе или деле. TH AI ответит со ссылками на закон.';

  @override
  String aiHi(String name) {
    return 'Здравствуйте, $name';
  }

  @override
  String get aiCapCites => 'Со ссылками на закон';

  @override
  String get aiCapPrivate => 'Личные данные скрываются';

  @override
  String get aiCapAlways => 'Отвечает 24/7';

  @override
  String get aiSuggestion1 => 'Меня вызвали на допрос. Какие у меня права?';

  @override
  String get aiSuggestion2 => 'Как составить договор аренды?';

  @override
  String get aiSuggestion3 => 'Мне 3 месяца не платят зарплату.';

  @override
  String get aiSuggestion4 => 'Хочу открыть ООО и защитить товарный знак.';

  @override
  String get aiInputHint => 'Написать TH AI…';

  @override
  String get aiSend => 'Отправить';

  @override
  String get aiDisclaimer =>
      'TH AI может ошибаться. Окончательное юридическое решение остаётся за адвокатом.';

  @override
  String get aiPrivacyNote =>
      'Личные данные (телефон, email, ПИНФЛ, паспорт) скрываются перед отправкой.';

  @override
  String get aiGuestDailyLimit =>
      'Бесплатные вопросы закончились. Чтобы продолжить, зарегистрируйтесь или войдите.';

  @override
  String get aiGuestTotalLimit =>
      'Бесплатные гостевые вопросы закончились. Зарегистрируйтесь, чтобы продолжить.';

  @override
  String get aiLimitReached =>
      'Вы исчерпали бесплатный лимит гостевых вопросов. Подтвердите номер телефона, чтобы продолжить.';

  @override
  String get aiGuestGateTitle => 'Бесплатный лимит исчерпан';

  @override
  String get aiGuestGateText =>
      'Зарегистрируйтесь и получите ещё 5 бесплатных вопросов.';

  @override
  String get aiGuestRegister => 'Регистрация';

  @override
  String get aiGuestLogin => 'Войти';

  @override
  String aiGuestRemaining(int count) {
    return 'Бесплатных вопросов без регистрации осталось: $count';
  }

  @override
  String get aiQuotaTitle => 'Месячный лимит исчерпан';

  @override
  String aiQuotaReached(int used, int limit) {
    return 'Месячный лимит искусственного интеллекта исчерпан ($used / $limit). Чтобы продолжить, обновите тариф.';
  }

  @override
  String get aiQuotaReachedShort =>
      'Месячный лимит искусственного интеллекта исчерпан. Чтобы продолжить, обновите тариф.';

  @override
  String get aiUpgradePlan => 'Обновить тариф';

  @override
  String get aiSources => 'Источники';

  @override
  String get aiCheckedDocs => 'Проверенные документы';

  @override
  String aiMoreSources(int count) {
    return 'Ещё $count';
  }

  @override
  String get aiShowMore => 'Показать полностью';

  @override
  String get aiShowLess => 'Свернуть';

  @override
  String get aiOpenSource => 'Открыть статью';

  @override
  String get aiCreateDocRequest => 'Создать запрос документа';

  @override
  String get aiThinkingSub => 'На основе законодательства Узбекистана';

  @override
  String get aiElapsed => 'Прошло времени';

  @override
  String get aiSlow =>
      'Ответ готовится. На сложный вопрос это может занять больше минуты.';

  @override
  String get aiStepThinking => 'Анализ вопроса';

  @override
  String get aiStepSearching => 'Поиск по базе законодательства';

  @override
  String get aiStepReading => 'Изучение нормативных актов';

  @override
  String get aiStepSelecting => 'Подбор нужных статей';

  @override
  String get aiStepWriting => 'Составление ответа';

  @override
  String get aiStepVerifying => 'Проверка ответа по источникам';

  @override
  String get aiLabelBadge => 'Создано ИИ';

  @override
  String get aiLabelText =>
      'Это не юридическая консультация. Уточните у юриста.';

  @override
  String get aiNotSent => 'Не удалось получить ответ на вопрос.';

  @override
  String get aiHeroTitle => 'TH AI';

  @override
  String get aiHeroFree => 'Бесплатно · 24/7';

  @override
  String get aiHeroLead =>
      'Мгновенный ответ на правовой вопрос — со ссылками на статьи закона.';

  @override
  String get aiSuggestionsTitle => 'Частые вопросы';

  @override
  String get aiHistoryTitle => 'Недавние чаты';

  @override
  String get aiTyping => 'Пишет ответ…';

  @override
  String get aiScrollDown => 'Вниз';

  @override
  String get aiAskHints =>
      'Опишите ситуацию простыми словами — Tezkor Himoya поймёт и подскажет путь к решению\nОпишите ситуацию простыми словами — Tezkor Himoya поймёт\nОпишите ситуацию простыми словами\nОпишите ситуацию…\nЧто случилось?';

  @override
  String get aiFeedbackAsk => 'Ответ был полезен?';

  @override
  String get aiFeedbackThanks => 'Спасибо!';

  @override
  String get aiFeedbackUp => 'Полезно';

  @override
  String get aiFeedbackDown => 'Бесполезно';

  @override
  String get aiFeedbackTitle => 'Оценка ответа';

  @override
  String get aiFeedbackLeadUp =>
      'Что понравилось в ответе? Ваша оценка помогает улучшать TH AI.';

  @override
  String get aiFeedbackLeadDown =>
      'Что пошло не так? Ваша оценка помогает улучшать TH AI.';

  @override
  String get aiFeedbackReason => 'Причина';

  @override
  String get aiFeedbackReasonPick => 'Выберите причину';

  @override
  String get aiFeedbackComment => 'Комментарий';

  @override
  String get aiFeedbackCommentHint => 'Если хотите, напишите подробнее';

  @override
  String get aiFeedbackSend => 'Отправить';

  @override
  String get aiFeedbackChange => 'Изменить оценку';

  @override
  String get aiFeedbackReasonHelpful => 'Помог';

  @override
  String get aiFeedbackReasonAccurate => 'Точно и верно';

  @override
  String get aiFeedbackReasonSavedTime => 'Сэкономил время';

  @override
  String get aiFeedbackReasonWrong => 'Неверная информация';

  @override
  String get aiFeedbackReasonIncomplete => 'Неполный ответ';

  @override
  String get aiFeedbackReasonUnclear => 'Непонятно';

  @override
  String get aiFeedbackReasonIrrelevant => 'Не по вопросу';

  @override
  String get aiFeedbackReasonSlow => 'Слишком медленно';

  @override
  String get aiFeedbackReasonUnsafe => 'Опасный совет';

  @override
  String get aiFeedbackReasonOther => 'Другое';

  @override
  String get aiWorkAskAi => 'Спросить TH AI';

  @override
  String get aiWorkQueueAi => 'TH AI: разобрать очередь';

  @override
  String get aiWorkAiMade => 'Подготовлено AI';

  @override
  String get aiWorkShare => 'Поделиться';

  @override
  String get aiWorkChoosePlan => 'Выбрать тариф';

  @override
  String get aiWorkCaseTools => 'AI-инструменты';

  @override
  String get aiWorkCaseToolsSummary => 'Резюме, хронология, вопросы и другое';

  @override
  String get aiWorkCaseToolsLead =>
      'Только по материалам этого дела; персональные данные маскируются перед отправкой во внешний AI.';

  @override
  String get aiWorkCaseToolSummary => 'Резюме дела';

  @override
  String get aiWorkCaseToolChronology => 'Хронология';

  @override
  String get aiWorkCaseToolMissingDocs => 'Недостающие документы';

  @override
  String get aiWorkCaseToolQuestions => 'Вопросы клиенту';

  @override
  String get aiWorkCaseToolCompare => 'Сравнить версии';

  @override
  String get aiWorkCaseToolRunning => 'Готовится…';

  @override
  String aiWorkCaseToolApproved(String date) {
    return 'Подтверждено · $date';
  }

  @override
  String get aiWorkCaseToolDraft => 'Неподтверждённый результат';

  @override
  String get aiWorkCaseEditHint => 'Отредактируйте текст и подтвердите.';

  @override
  String get aiWorkCaseApprove => 'Подтвердить';

  @override
  String get aiWorkCaseSaved => 'Результат подтверждён и сохранён';

  @override
  String get aiWorkCaseSaveError =>
      'Не удалось сохранить результат. Попробуйте ещё раз.';

  @override
  String get aiWorkCaseRegenerate => 'Подготовить заново';

  @override
  String get aiWorkCaseError => 'Не удалось получить результат AI.';

  @override
  String get aiWorkCaseErrQuota =>
      'Лимит AI-запросов исчерпан. Чтобы продолжить, выберите тариф.';

  @override
  String get aiWorkCaseErrDenied => 'AI-инструменты недоступны для этого дела.';

  @override
  String get aiWorkCaseErrRate =>
      'Слишком много запросов. Попробуйте чуть позже.';

  @override
  String get aiWorkCaseEmptyResult =>
      'AI вернул пустой результат. Подготовьте заново чуть позже.';

  @override
  String get aiWorkSearchOrders =>
      'Услуга, номер дела или клиент\nУслуга или клиент\nПоиск';

  @override
  String get aiWorkSearchUrgent =>
      'Клиент, номер дела, запрос или услуга\nКлиент, номер или услуга\nПоиск';

  @override
  String get aiWorkSearchDocs =>
      'Клиент, документ или услуга\nКлиент или документ\nПоиск';

  @override
  String get aiWorkSearchCases =>
      'Клиент, тип дела, номер или следующий шаг\nКлиент, тип дела или номер\nПоиск';

  @override
  String get aiWorkSearchClear => 'Очистить поиск';

  @override
  String get aiWorkFilters => 'Фильтры';

  @override
  String aiWorkFiltersCount(int n) {
    return 'Фильтры: $n';
  }

  @override
  String get aiWorkFilterReset => 'Сбросить фильтры';

  @override
  String get aiWorkFilterShow => 'Показать результаты';

  @override
  String get aiWorkOwner => 'Кто взял';

  @override
  String get aiWorkOwnerAll => 'Все';

  @override
  String get aiWorkOwnerFree => 'Не взятые';

  @override
  String get aiWorkOwnerMine => 'Взял я';

  @override
  String get aiWorkOwnerOthers => 'Взял другой адвокат';

  @override
  String get aiWorkKind => 'Тип услуги';

  @override
  String get aiWorkKindAll => 'Все типы';

  @override
  String get aiWorkPeriod => 'Период';

  @override
  String get aiWorkPeriodAll => 'За всё время';

  @override
  String get aiWorkPeriodToday => 'Сегодня';

  @override
  String get aiWorkPeriodWeek => 'Последние 7 дней';

  @override
  String get aiWorkPeriodMonth => 'Последние 30 дней';

  @override
  String get aiWorkSort => 'Сортировка';

  @override
  String get aiWorkSortAttention => 'По важности';

  @override
  String get aiWorkSortNew => 'Сначала новые';

  @override
  String get aiWorkSortOld => 'Сначала старые';

  @override
  String get aiWorkFlow => 'Тип работы';

  @override
  String get aiWorkFlowAll => 'Все';

  @override
  String get aiWorkDocType => 'Тип документа';

  @override
  String get aiWorkDocTypeAll => 'Все типы';

  @override
  String get aiWorkCaseStatus => 'Статус';

  @override
  String get aiWorkCaseStatusAll => 'Все статусы';

  @override
  String get aiWorkEmptyFiltered => 'По фильтру ничего не найдено';

  @override
  String get aiWorkEmptyFilteredText =>
      'Измените или сбросьте поиск и фильтры.';

  @override
  String get aiWorkDoneGroup => 'Завершённые';

  @override
  String get aiWorkCancelledGroup => 'Отменённые';

  @override
  String get aiWorkDocLate => 'Ждёт больше 24 часов';

  @override
  String get aiWorkReadOnly =>
      'Только просмотр: запросом управляет оператор Tezkor Himoya.';

  @override
  String get aiWorkSourceTitle => 'С чего открыть редактор?';

  @override
  String get aiWorkSourceLead =>
      'Выбранное откроется в редакторе. При смене источника текущая сессия редактора закрывается.';

  @override
  String get aiWorkSourceError =>
      'Не удалось сменить источник. Попробуйте ещё раз.';

  @override
  String get aiWorkSourceClaimFirst =>
      'Перед открытием редактора работу нужно взять из общей очереди.';

  @override
  String get aiWorkSourceDocxOnly => 'Источником может быть только файл .docx.';

  @override
  String get aiWorkSourceUploadHint => 'Загрузите свой файл .docx';

  @override
  String get aiWorkSourceTemplate => 'Чистый шаблон';

  @override
  String get aiWorkSourceBlank => 'Пустой документ';

  @override
  String get aiWorkSourceAiDraft => 'Черновик от ИИ';

  @override
  String get aiWorkSourceAttachment => 'Файл клиента';

  @override
  String get aiWorkSourceUpload => 'Загрузить свой файл';

  @override
  String get aiWorkSourceCurrent => 'Текущий источник';

  @override
  String get aiWorkSourceChanged => 'Источник редактора изменён';

  @override
  String get aiWorkSourceEntry => 'Источник редактора';

  @override
  String get aiWorkSourceEmpty =>
      'Других источников для этой работы нет. Можно загрузить свой файл.';

  @override
  String get authTitle => 'Вход';

  @override
  String get authLoginTitle => 'Вход в Tezkor Himoya';

  @override
  String get authLoginSubtitle => 'Войдите по номеру телефона';

  @override
  String get authLoginNote =>
      'Телефон и пароль используются только для безопасного входа.';

  @override
  String get authLoginFailed => 'Неверный телефон или пароль.';

  @override
  String authRetryIn(int seconds) {
    return 'Повторить через $seconds с';
  }

  @override
  String get authForgotPassword => 'Забыли пароль?';

  @override
  String get authNoAccount => 'Нет аккаунта?';

  @override
  String get authCreateAccount => 'Создать аккаунт';

  @override
  String get authHaveAccount => 'Уже есть аккаунт?';

  @override
  String get authGoLogin => 'Войти';

  @override
  String get authGuestAi => 'Спросить ИИ-помощника без регистрации';

  @override
  String get authServerError => 'Что-то пошло не так. Попробуйте чуть позже.';

  @override
  String get authTwoFaStartError =>
      'Не удалось начать подтверждение. Попробуйте войти ещё раз.';

  @override
  String get authLoginRequired =>
      'Аккаунт создан. В целях безопасности войдите с двухфакторным подтверждением.';

  @override
  String get authAccountCreated =>
      'Аккаунт создан. Войдите по номеру телефона и паролю.';

  @override
  String get authPhoneExists =>
      'Этот номер уже зарегистрирован. Войдите в аккаунт.';

  @override
  String get authTwoFaTitle => 'Двухфакторное подтверждение';

  @override
  String authTwoFaSubtitle(String phone) {
    return 'Введите код, отправленный на $phone';
  }

  @override
  String get authTwoFaTotpSubtitle =>
      'Введите 6-значный код из приложения-аутентификатора';

  @override
  String get authTwoFaVerify => 'Подтвердить и войти';

  @override
  String get authTwoFaTimedOut =>
      'Время подтверждения истекло. Войдите снова и введите новый код из приложения.';

  @override
  String get authTwoFaSignInAgain => 'Войти снова';

  @override
  String get authTwoFaMissing => 'Подтверждение не найдено. Войдите снова.';

  @override
  String get authOtpIncorrect => 'Неверный код. Попробуйте снова.';

  @override
  String get authOtpExpired => 'Срок кода истёк. Запросите новый.';

  @override
  String authOtpExpiresIn(String time) {
    return 'Код действует ещё $time';
  }

  @override
  String authOtpBlockedFor(String time) {
    return 'Ввести код снова можно через $time.';
  }

  @override
  String get authOtpBlockedTitle => 'Ввод кода временно заблокирован';

  @override
  String get authOtpBlockedOver => 'Блокировка снята';

  @override
  String get authOtpBlockedOverText =>
      'Запросите новый код. Старый больше не действует.';

  @override
  String get authOtpNewCode => 'Получить новый код';

  @override
  String get authOtpResend => 'Отправить код повторно';

  @override
  String authOtpResendIn(String time) {
    return 'Повторная отправка через $time';
  }

  @override
  String get authOtpResent =>
      'Новый код отправлен. Предыдущий код больше не действует.';

  @override
  String get authOtpResendError =>
      'Не удалось отправить код повторно. Попробуйте чуть позже.';

  @override
  String get authChannelPickerLabel =>
      'Где вы хотите получать код подтверждения?';

  @override
  String get authChannelPickerHint =>
      'Позже это можно изменить в настройках профиля.';

  @override
  String get authChannelTelegramBot => 'Telegram-бот Tezkor Himoya';

  @override
  String get authChannelTelegramBotDesc =>
      'Код придёт от Telegram-бота Tezkor Himoya Verification Codes.';

  @override
  String get authChannelSms => 'SMS';

  @override
  String get authChannelSmsDesc =>
      'Код придёт SMS-сообщением на этот номер телефона.';

  @override
  String get authChannelGateway => 'Telegram Verification Codes';

  @override
  String get authChannelGatewayDesc =>
      'Код придёт через официальный сервис подтверждения Telegram.';

  @override
  String get authSentToTelegramBot =>
      'Код отправлен в Telegram-бот Tezkor Himoya. Откройте бот и введите полученный 6-значный код.';

  @override
  String authSentToSms(String phone) {
    return 'Код отправлен SMS на номер $phone.';
  }

  @override
  String authSentToGateway(String phone) {
    return 'Код отправлен на номер $phone через Telegram Verification Codes.';
  }

  @override
  String authChannelUnavailable(String method) {
    return 'Не удалось отправить код через «$method»: сервис временно недоступен. Выберите другой способ или повторите попытку чуть позже.';
  }

  @override
  String get authOtherMethod => 'Получить код другим способом';

  @override
  String authSendVia(String method) {
    return 'Отправить через «$method»';
  }

  @override
  String get authOpenTelegram => 'Получить код в Telegram';

  @override
  String get authRoleClient => 'Клиент';

  @override
  String get authRoleLawyer => 'Юрист';

  @override
  String get authRoleAdvocate => 'Адвокат';

  @override
  String get authFirstName => 'Имя';

  @override
  String get authLastName => 'Фамилия';

  @override
  String get authRegion => 'Регион';

  @override
  String get authRegionTashkent => 'город Ташкент';

  @override
  String get authRegionSamarkand => 'Самарканд';

  @override
  String get authRegionFergana => 'Фергана';

  @override
  String get authRegionBukhara => 'Бухара';

  @override
  String get authRegionNamangan => 'Наманган';

  @override
  String get authRegionAndijan => 'Андижан';

  @override
  String get authRegionKashkadarya => 'Кашкадарья';

  @override
  String get authRegionKhorezm => 'Хорезм';

  @override
  String get authRegionJizzakh => 'Джизак';

  @override
  String get authRegionNavoi => 'Навои';

  @override
  String get authRegionKarakalpakstan => 'Республика Каракалпакстан';

  @override
  String get authRegionSyrdarya => 'Сырдарья';

  @override
  String get authRegionSurkhandarya => 'Сурхандарья';

  @override
  String get authRegionTashkentRegion => 'Ташкентская область';

  @override
  String get authPasswordHint => 'Используйте не менее 8 символов.';

  @override
  String get authStartError =>
      'Не удалось начать регистрацию. Попробуйте снова.';

  @override
  String get authVerifyTitle => 'Подтвердите телефон';

  @override
  String get authPendingTitle => 'Заявка отправлена';

  @override
  String get authPendingHint =>
      'Вы сможете войти после одобрения администратором.';

  @override
  String get authPendingToLogin => 'Перейти ко входу';

  @override
  String get authResetTitle => 'Сброс пароля';

  @override
  String get authResetSubtitle =>
      'Введите номер телефона. Мы отправим код подтверждения.';

  @override
  String get authResetNewPassword => 'Новый пароль';

  @override
  String get authResetDone => 'Пароль обновлён';

  @override
  String get authResetDoneText => 'Теперь вы можете войти с новым паролем.';

  @override
  String get authResetBackToLogin => 'Вернуться ко входу';

  @override
  String get authResetError => 'Не удалось выполнить. Попробуйте снова.';

  @override
  String get authStaffText =>
      'Это аккаунт сотрудника. Рабочее место сотрудников доступно только на веб-сайте. Откройте его в браузере.';

  @override
  String get authStaffOpenWeb => 'Открыть сайт';

  @override
  String get authSignOut => 'Выйти';

  @override
  String get authLoginHeadline => 'Войдите в аккаунт';

  @override
  String get authWelcomeTitle => 'Юридическая помощь всегда рядом';

  @override
  String get authWelcomeSubtitle =>
      'Адвокаты и юристы, ИИ-помощник и нужные документы в одном приложении.';

  @override
  String get authOr => 'или';

  @override
  String get authConsentDocsLoading => 'Загружаем документы…';

  @override
  String get authConsentMissing => 'Чтобы продолжить, примите документы.';

  @override
  String authChannelSubtitle(String phone) {
    return 'Отправим 6-значный код для подтверждения номера $phone.';
  }

  @override
  String get authOtpTitle => 'Введите код';

  @override
  String authRegisterStep(int step, int total) {
    return 'Шаг $step из $total';
  }

  @override
  String get authRegisterSubtitle => 'Номер телефона подтвердим кодом.';

  @override
  String get authProEntryTitle => 'Вы адвокат или юрист?';

  @override
  String get authProEntrySubtitle => 'Предлагайте свои услуги клиентам';

  @override
  String get authProAccountAdvocate => 'Аккаунт адвоката';

  @override
  String get authProAccountLawyer => 'Аккаунт юриста';

  @override
  String get authProChange => 'Изменить';

  @override
  String get authProSheetTitle => 'Кем вы работаете?';

  @override
  String authProSheetRule(String advocate, String lawyer) {
    return 'Если у вас есть лицензия адвоката, выберите «$advocate», если нет — «$lawyer».';
  }

  @override
  String get authProSheetNote =>
      'После регистрации заполните профиль и документы. Когда Tezkor Himoya их проверит, ваш профиль увидят клиенты.';

  @override
  String get authProStayClient => 'Продолжить как клиент';

  @override
  String authConsentAddedForPro(String terms) {
    return 'В раздел «$terms» добавлены документы для адвокатов и юристов. Ознакомьтесь и отметьте снова.';
  }

  @override
  String get authGetCode => 'Получить код';

  @override
  String authGetCodeIn(String time) {
    return 'Получить код через $time';
  }

  @override
  String get authOpeningLogin => 'Открываем страницу входа…';

  @override
  String get authConsentTitle => 'Я принимаю условия';

  @override
  String authConsentText(String docs) {
    return 'Я ознакомился(-лась) с документами: $docs — и принимаю их.';
  }

  @override
  String get authConsentAnd => ' и ';

  @override
  String get authRegisterDoneTitle => 'Аккаунт создан';

  @override
  String get authSigningIn => 'Входим в приложение…';

  @override
  String authResetCodeSent(String phone) {
    return 'Если номер $phone зарегистрирован, код отправлен способом, выбранным в вашем аккаунте.';
  }

  @override
  String get authResetPasswordTitle => 'Придумайте новый пароль';

  @override
  String get authResetPasswordSubtitle =>
      'Не короче 8 символов — такой, чтобы легко запомнить.';

  @override
  String get authResetRepeat => 'Повторите пароль';

  @override
  String get authResetMismatch => 'Пароли не совпадают';

  @override
  String get authReferralToggle => 'Есть код приглашения?';

  @override
  String get authReferralCode => 'Код приглашения';

  @override
  String get authReferralChecking => 'Проверяем код';

  @override
  String get authReferralHint => 'Если кода нет, оставьте поле пустым.';

  @override
  String authReferralFrom(String name) {
    return 'Пригласил(а): $name';
  }

  @override
  String get authReferralNotFound => 'Такой код приглашения не найден.';

  @override
  String get authReferralFormat => 'В коде не меньше 3 символов.';

  @override
  String get authRegionInvalid => 'Выберите регион из списка ещё раз.';

  @override
  String get calendarTitle => 'Календарь';

  @override
  String get calendarAddTooltip => 'Новое событие';

  @override
  String get calendarPrevMonth => 'Предыдущий месяц';

  @override
  String get calendarNextMonth => 'Следующий месяц';

  @override
  String get calendarToday => 'Сегодня';

  @override
  String calendarDayToday(String date) {
    return 'Сегодня, $date';
  }

  @override
  String calendarDayTomorrow(String date) {
    return 'Завтра, $date';
  }

  @override
  String get calendarWeekdays => 'Пн,Вт,Ср,Чт,Пт,Сб,Вс';

  @override
  String calendarCellEvents(int count) {
    return 'Событий: $count';
  }

  @override
  String get calendarDayEmpty => 'На этот день нет событий и задач.';

  @override
  String get calendarAddEvent => 'Добавить событие';

  @override
  String get calendarUpcoming => 'Ближайшие';

  @override
  String get calendarEmptyTitle => 'Пока нет событий';

  @override
  String get calendarEmptyText => 'Здесь появятся заседания, встречи и сроки.';

  @override
  String get calendarTypeHearing => 'Заседание';

  @override
  String get calendarTypeInvestigative => 'Следственное действие';

  @override
  String get calendarTypeMeeting => 'Встреча';

  @override
  String get calendarTypeFilingDeadline => 'Срок подачи документов';

  @override
  String get calendarTypeAppealDeadline => 'Срок апелляции';

  @override
  String get calendarTypeDeadline => 'Срок';

  @override
  String get calendarTypeOther => 'Событие';

  @override
  String get calendarReminderNone => 'Без напоминания';

  @override
  String get calendarReminderAtStart => 'В момент начала';

  @override
  String calendarReminderMinutes(int n) {
    return 'За $n мин.';
  }

  @override
  String calendarReminderHours(int n) {
    return 'За $n ч.';
  }

  @override
  String calendarReminderDays(int n) {
    return 'За $n дн.';
  }

  @override
  String get calendarStatusCancelled => 'Отменено';

  @override
  String get calendarStatusDone => 'Проведено';

  @override
  String get calendarActionIcs => 'Добавить в календарь телефона';

  @override
  String get calendarActionCase => 'Открыть дело';

  @override
  String get calendarActionDelete => 'Удалить';

  @override
  String get calendarDeleteTitle => 'Удалить событие?';

  @override
  String calendarDeleteText(String title) {
    return '«$title» будет удалено из календаря.';
  }

  @override
  String get calendarDeleted => 'Событие удалено';

  @override
  String get calendarDeleteFailed => 'Событие не удалено';

  @override
  String get calendarIcsFailed => 'Не удалось скачать файл .ics';

  @override
  String get calendarFormTitle => 'Новое событие';

  @override
  String get calendarGroupTime => 'Время';

  @override
  String get calendarGroupMore => 'Дополнительно';

  @override
  String get calendarFieldType => 'Тип';

  @override
  String get calendarFieldTitle => 'Название';

  @override
  String get calendarFieldTitleHint => 'Например, заседание по трудовому спору';

  @override
  String get calendarFieldDate => 'Дата';

  @override
  String get calendarFieldStart => 'Начало';

  @override
  String get calendarFieldEnd => 'Окончание';

  @override
  String get calendarFieldEndNone => 'Не указано';

  @override
  String get calendarEndClear => 'Убрать время окончания';

  @override
  String get calendarFieldLocation => 'Место';

  @override
  String get calendarFieldLocationHint => 'Суд или адрес';

  @override
  String get calendarFieldReminder => 'Напоминание';

  @override
  String get calendarFieldCase => 'Дело';

  @override
  String get calendarCaseNone => 'Без привязки к делу';

  @override
  String get calendarCaseSheet => 'Выберите дело';

  @override
  String get calendarCasesFailed => 'Не удалось загрузить список дел';

  @override
  String get calendarCreated => 'Событие добавлено';

  @override
  String get calendarErrTitle => 'Введите название события';

  @override
  String get calendarErrEnd => 'Окончание должно быть позже начала';

  @override
  String get calendarCalcTitle => 'Калькулятор сроков';

  @override
  String get calendarCalcKind => 'Тип срока';

  @override
  String get calendarCalcAppeal => 'Апелляция';

  @override
  String get calendarCalcDocument => 'Подача документов';

  @override
  String get calendarCalcComplaint => 'Жалоба';

  @override
  String get calendarCalcGeneral => 'Общий';

  @override
  String get calendarCalcRuleMonth => '1 месяц';

  @override
  String calendarCalcRuleDays(int n) {
    return '$n дней';
  }

  @override
  String get calendarCalcBaseDate => 'Базовая дата';

  @override
  String get calendarCalcBaseDateNote => 'Дата решения или документа';

  @override
  String get calendarCalcPickDate => 'Выберите дату';

  @override
  String get calendarCalcEventTitle => 'Название записи в календаре';

  @override
  String get calendarCalcEventTitleHint =>
      'Например, апелляция по делу Иванова';

  @override
  String get calendarCalcAdd => 'Добавить в календарь';

  @override
  String get calendarCalcAddNote => 'Напоминание за 1 день';

  @override
  String get calendarCalcSubmit => 'Рассчитать';

  @override
  String get calendarCalcResult => 'Крайний срок';

  @override
  String get calendarCalcAdded =>
      'Добавлено в календарь, напоминание запланировано.';

  @override
  String get calendarCalcNotAdded => 'В календарь не добавлено.';

  @override
  String get calendarCalcError => 'Не удалось рассчитать. Проверьте дату.';

  @override
  String get calendarCalcErrBase => 'Выберите базовую дату';

  @override
  String get calendarCalcShow => 'Показать в календаре';

  @override
  String get calendarCaseSelected => 'Выбранное дело';

  @override
  String get calendarEditTitle => 'Изменить событие';

  @override
  String get calendarFormLead =>
      'Добавьте в календарь заседание, встречу или срок.';

  @override
  String get calendarEditLead =>
      'После сохранения событие обновится в календаре.';

  @override
  String get calendarSectionType => 'Тип события';

  @override
  String get calendarQuickTomorrow => 'Завтра';

  @override
  String get calendarQuickWeek => 'Через неделю';

  @override
  String get calendarDateOther => 'Другая дата';

  @override
  String get calendarReminderCaption => 'За сколько до события напомнить';

  @override
  String get calendarActionEdit => 'Изменить';

  @override
  String get calendarUpdated => 'Событие сохранено';

  @override
  String get calendarUpcomingMore => 'Показать ещё';

  @override
  String get calendarCalcToolLead =>
      'Рассчитайте срок апелляции, жалобы или подачи документа';

  @override
  String get calendarCalcHeroLead =>
      'Посчитаем последний день срока от даты решения или документа.';

  @override
  String calendarCalcRuleCaption(String rule) {
    return 'Срок: $rule';
  }

  @override
  String get calendarAddChoose => 'Что добавить?';

  @override
  String get calendarAddEventShort => 'Событие';

  @override
  String get calendarAddEventLead => 'Заседание, встреча или срок';

  @override
  String get calendarAddTask => 'Задача';

  @override
  String get calendarAddTaskLead => 'Для себя. Появится и в «Моих задачах»';

  @override
  String get calendarDayTasks => 'Задачи';

  @override
  String get calendarTaskCreated => 'Задача добавлена';

  @override
  String get calendarTaskFailed => 'Не удалось изменить задачу';

  @override
  String get calendarAdd => 'Добавить';

  @override
  String get calendarTaskDone => 'Выполнено';

  @override
  String get calendarTaskReopen => 'Открыть снова';

  @override
  String get callBackgroundTitle => 'Эффекты фона';

  @override
  String get callBackgroundBlurSection => 'Размытие';

  @override
  String get callBackgroundImageSection => 'Фон';

  @override
  String get callBackgroundNone => 'Нет';

  @override
  String get callBackgroundBlurLight => 'Слабое';

  @override
  String get callBackgroundBlurStrong => 'Сильное';

  @override
  String get callBackgroundStudio => 'Студия';

  @override
  String get callBackgroundOffice => 'Офис';

  @override
  String get callBackgroundBrand => 'Синий';

  @override
  String get callBackgroundWarm => 'Тёплый';

  @override
  String get callBackgroundOff => 'Выключены';

  @override
  String get callBackgroundBlurLightName => 'Слабое размытие';

  @override
  String get callBackgroundBlurStrongName => 'Сильное размытие';

  @override
  String callBackgroundImageName(String name) {
    return 'Фон: $name';
  }

  @override
  String get callBackgroundCameraOff => 'Фон включится вместе с камерой.';

  @override
  String get callBackgroundBackCamera =>
      'Фон работает только с фронтальной камерой.';

  @override
  String get callBackgroundFailed =>
      'Не удалось применить фон. Попробуйте ещё раз.';

  @override
  String get callBackgroundPrivate => 'Собеседник не видит вашу комнату.';

  @override
  String get callBackgroundHint => 'Выберите размытие или фон.';

  @override
  String get callQualityVideoPaused =>
      'Слабый интернет, видео временно выключено';

  @override
  String get callQualityVideoBack =>
      'Связь восстановилась, видео снова включено';

  @override
  String callQualitySharing(String name) {
    return '$name показывает экран';
  }

  @override
  String callQualityScreenOf(String name) {
    return 'Экран: $name';
  }

  @override
  String callQualityCameraOf(String name) {
    return 'Камера: $name';
  }

  @override
  String get callQualityZoomReset => 'Исходный размер';

  @override
  String get callQualityLayoutGrid => 'Сетка';

  @override
  String get callQualityLayoutSpeaker => 'Докладчик';

  @override
  String get callQualityPin => 'Показать крупно';

  @override
  String get callQualityUnpin => 'Открепить';

  @override
  String get callQualityPinned => 'Закреплено';

  @override
  String get callRecordingStart => 'Записать';

  @override
  String get callRecordingStop => 'Остановить запись';

  @override
  String get callRecordingWaiting => 'Ждём ответа';

  @override
  String get callRecordingStartTitle => 'Записать встречу?';

  @override
  String get callRecordingLeadSeller =>
      'Записывается только звук. Сначала спросим согласие клиента.';

  @override
  String get callRecordingLeadClient =>
      'Записывается только звук. Запись начнётся после разрешения адвоката.';

  @override
  String get callRecordingLeadNoClient =>
      'Записывается только звук. Все участники будут уведомлены.';

  @override
  String get callRecordingAskConsent => 'Запросить согласие';

  @override
  String get callRecordingAskPermission => 'Запросить разрешение';

  @override
  String get callRecordingStartNow => 'Начать запись';

  @override
  String get callRecordingWaitingConsent => 'Ждём согласия клиента';

  @override
  String get callRecordingWaitingPermission => 'Ждём разрешения адвоката';

  @override
  String get callRecordingWaitingLead =>
      'Записывается только звук. Без ответа запись не начнётся.';

  @override
  String callRecordingConsentTitle(String name) {
    return '$name хочет записать разговор';
  }

  @override
  String get callRecordingConsentLead =>
      'Записывается только звук. Вы согласны?';

  @override
  String get callRecordingConsentYes => 'Согласен(на)';

  @override
  String get callRecordingConsentNo => 'Не согласен(на)';

  @override
  String callRecordingAskTitle(String name) {
    return '$name просит разрешение на запись';
  }

  @override
  String get callRecordingAskLead =>
      'Записывается только звук. Все участники будут уведомлены.';

  @override
  String get callRecordingAllow => 'Разрешить';

  @override
  String get callRecordingDeny => 'Отклонить';

  @override
  String callRecordingSeconds(int s) {
    return '$s с';
  }

  @override
  String get callRecordingRecording => 'Запись';

  @override
  String callRecordingByOthers(String names) {
    return '$names: идёт запись встречи';
  }

  @override
  String callRecordingStartedBy(String name) {
    return '$name начал(а) запись';
  }

  @override
  String callRecordingStoppedBy(String name) {
    return '$name остановил(а) запись';
  }

  @override
  String callRecordingConsentGiven(String name) {
    return '$name согласен(на), запись началась';
  }

  @override
  String callRecordingConsentRefused(String name) {
    return '$name не согласен(на), запись не ведётся';
  }

  @override
  String callRecordingRefusedStopped(String name) {
    return '$name не согласен(на). Запись остановлена и удалена';
  }

  @override
  String callRecordingRefusedDeleted(String name) {
    return '$name не согласен(на), запись удалена';
  }

  @override
  String callRecordingRefusedDeleteFailed(String name) {
    return '$name не согласен(на). Удалите запись в разделе «Записи встреч»';
  }

  @override
  String callRecordingAllowedBy(String name) {
    return '$name разрешил(а), запись началась';
  }

  @override
  String callRecordingDeniedBy(String name) {
    return '$name отклонил(а) запись';
  }

  @override
  String get callRecordingNoAnswer => 'Нет ответа, запись не началась';

  @override
  String get callRecordingWebClient =>
      'Клиент на сайте. Он только видит, что идёт запись';

  @override
  String get callRecordingNeedApprover =>
      'Нужно разрешение адвоката. Сейчас его нет во встрече';

  @override
  String get callRecordingNotifyFailed =>
      'Не удалось уведомить участников, запись не началась';

  @override
  String get callRecordingCallOver => 'Звонок уже завершён, запись не началась';

  @override
  String get callRecordingFailed => 'Не удалось записать. Попробуйте ещё раз.';

  @override
  String get callRecordingNoAudio => 'Звук не поступает, запись остановлена';

  @override
  String get callRecordingTooShort => 'Слишком короткая запись, не сохранена';

  @override
  String get callRecordingDiskFull =>
      'Память заполнена. Запись остановлена и сохранена';

  @override
  String get callRecordingLimit =>
      'Достигнут предел записи в 4 часа. Запись остановлена и сохранена';

  @override
  String get callRecordingStopTitle => 'Остановить запись?';

  @override
  String get callRecordingStopLead =>
      'Запись появится в разделе «Записи встреч».';

  @override
  String get callRecordingStopConfirm => 'Остановить и сохранить';

  @override
  String get callRecordingKeep => 'Продолжить';

  @override
  String get callRecordingSaved => 'Запись сохранена';

  @override
  String get callRecordingSavedWhere => 'В разделе «Записи встреч»';

  @override
  String callRecordingSavedAfterCall(String duration) {
    return 'Запись встречи сохранена · $duration';
  }

  @override
  String get callRecordingShare => 'Поделиться';

  @override
  String get callRecordingOpen => 'Открыть';

  @override
  String get callRecordingNewcomer => 'Эта встреча записывается';

  @override
  String get callRecordingA11y => 'Идёт запись';

  @override
  String get callRecordingLateTitle => 'Встреча записывается';

  @override
  String get callRecordingLateLead =>
      'Чтобы говорить и включить камеру, дайте согласие на запись.';

  @override
  String get callRecordingLateFailed => 'Ответ не дошёл. Попробуйте ещё раз.';

  @override
  String get callRingMissed => 'Пропущенный звонок';

  @override
  String callRingMissedFrom(String name) {
    return 'Пропущенный звонок: $name';
  }

  @override
  String get callRingSupport => 'Служба поддержки Tezkor Himoya';

  @override
  String callRingMeetingMissed(String name) {
    return 'Встреча продолжается. Приглашение от $name.';
  }

  @override
  String get callRingMeetingMissedNoName =>
      'Встреча продолжается. Вы ещё не присоединились.';

  @override
  String callRoomTimeLeft(String time) {
    return 'Осталось $time';
  }

  @override
  String callRoomPausedTime(String time) {
    return 'Пауза · $time';
  }

  @override
  String get callRoomTimeWarning => 'До конца встречи 2 минуты';

  @override
  String get callRoomTimeWarningHost =>
      'До конца встречи 2 минуты. Продлить можно в «Ещё».';

  @override
  String get callRoomTimeUp => 'Время встречи истекло';

  @override
  String get callRoomLiveLeft => 'осталось';

  @override
  String get callRoomLivePaused => 'пауза';

  @override
  String get callRoomPausedShort => 'Пауза';

  @override
  String get callRoomMore => 'Ещё';

  @override
  String callRoomPeopleCount(int n) {
    return 'Участники · $n';
  }

  @override
  String get callRoomPeopleTitle => 'Участники';

  @override
  String get callRoomInvite => 'Добавить участника';

  @override
  String callRoomPause(int n) {
    return 'Пауза · $n мин';
  }

  @override
  String get callRoomPauseHint =>
      'Время не идёт, микрофон и камера выключаются';

  @override
  String get callRoomResume => 'Продолжить';

  @override
  String get callRoomResumeHint => 'Таймер снова пойдёт';

  @override
  String callRoomFreeExtend(int n) {
    return '+$n мин бесплатно';
  }

  @override
  String get callRoomFreeExtendHint => 'Один раз, без оплаты';

  @override
  String get callRoomPaidExtend => 'Продлить встречу';

  @override
  String callRoomPaidExtendHint(String price) {
    return '$price за минуту · платит клиент';
  }

  @override
  String get callRoomPaidExtendPaused =>
      'Встреча на паузе. Сначала продолжите её';

  @override
  String get callRoomEndAll => 'Завершить для всех';

  @override
  String get callRoomEndAllHint => 'Встреча закроется для всех участников';

  @override
  String get callRoomLeave => 'Выйти самому';

  @override
  String get callRoomLeaveHint => 'Встреча продолжится для остальных';

  @override
  String get callRoomPausedToast => 'Встреча приостановлена, время не идёт.';

  @override
  String get callRoomExtendedToast => 'Встреча продлена.';

  @override
  String get callRoomFreeUsed => 'Бесплатное продление уже использовано.';

  @override
  String get callRoomActionGone => 'Это действие вам недоступно.';

  @override
  String get callRoomPauseError => 'Не удалось приостановить встречу.';

  @override
  String get callRoomResumeError => 'Не удалось продолжить встречу.';

  @override
  String get callRoomExtendError => 'Не удалось продлить.';

  @override
  String get callRoomExtendTitle => 'Продлить встречу';

  @override
  String get callRoomExtendLead =>
      'Клиент оплачивает через Click или ATMOS. До ответа встреча на паузе. Если ответа нет 5 минут, встреча продолжится с оставшимся временем.';

  @override
  String callRoomMinutes(int n) {
    return '$n мин';
  }

  @override
  String callRoomPricePerMinute(String price) {
    return '$price за минуту';
  }

  @override
  String callRoomTotal(String amount) {
    return 'Итого: $amount';
  }

  @override
  String get callRoomExtendAsk => 'Запросить оплату';

  @override
  String get callRoomExtWaitTitle => 'Ждём подтверждения клиента';

  @override
  String callRoomExtWaitLead(int minutes, String amount) {
    return 'Запрошена оплата $amount за продление встречи на $minutes мин. Клиент оплачивает через Click или ATMOS.';
  }

  @override
  String get callRoomExtExpiry =>
      'Если ответа не будет в течение 5 минут, встреча продолжится с оставшимся временем.';

  @override
  String callRoomExtLeft(String time) {
    return 'На ответ осталось: $time';
  }

  @override
  String get callRoomExtAskTitle => 'Запрошено продление встречи';

  @override
  String callRoomExtAskLead(int minutes, String amount) {
    return 'Адвокат хочет продлить встречу на $minutes мин. Стоимость: $amount.';
  }

  @override
  String get callRoomExtAskNote =>
      'Если подтвердите, откроется страница оплаты. Оплата проходит через Click или ATMOS.';

  @override
  String get callRoomExtConfirm => 'Подтвердить';

  @override
  String get callRoomExtDecline => 'Отклонить';

  @override
  String get callRoomExtYesNote =>
      'Ваш ответ передан адвокату. Встреча продолжится после подтверждения оплаты.';

  @override
  String get callRoomExtNoNote =>
      'Вы отклонили продление. Встреча продолжится с оставшимся временем.';

  @override
  String get callRoomExtPeerYes =>
      'Клиент подтвердил продление. Ожидается оплата.';

  @override
  String get callRoomExtPeerNo => 'Клиент отклонил продление.';

  @override
  String get callRoomExtSendFailed => 'Ответ не отправлен. Попробуйте ещё раз.';

  @override
  String get callRoomExtPayOpened =>
      'Страница оплаты открыта. Встреча продолжится после подтверждения оплаты.';

  @override
  String get callRoomExtPayReopen => 'Открыть страницу оплаты снова';

  @override
  String get callRoomExtPaid => 'Оплата получена. Встреча продолжается.';

  @override
  String get callRoomExtPayLinkMissing =>
      'Не удалось открыть страницу оплаты. Напишите в поддержку.';

  @override
  String callRoomExtPayLeft(String time) {
    return 'На оплату: $time';
  }

  @override
  String get callRoomHost => 'Организатор';

  @override
  String get callRoomStatusLive => 'На связи';

  @override
  String get callRoomStatusInvited => 'Приглашён';

  @override
  String get callRoomStatusLeft => 'Вышел';

  @override
  String get callRoomStatusDeclined => 'Отклонил';

  @override
  String get callRoomStatusRemoved => 'Удалён';

  @override
  String get callRoomStatusSpeaking => 'Говорит';

  @override
  String callRoomYouSuffix(String name) {
    return '$name (вы)';
  }

  @override
  String get callRoomMute => 'Заглушить';

  @override
  String get callRoomUnmute => 'Включить звук';

  @override
  String get callRoomRemove => 'Удалить';

  @override
  String callRoomRemoveTitle(String name) {
    return 'Удалить $name из встречи?';
  }

  @override
  String get callRoomRemoveLead => 'Вернуться в эту встречу будет нельзя.';

  @override
  String get callRoomPeopleEmpty => 'Пока никто не присоединился';

  @override
  String get callRoomMicOn => 'Микрофон включён';

  @override
  String get callRoomActionFailed =>
      'Не удалось выполнить. Попробуйте ещё раз.';

  @override
  String get callRoomInviteTitle => 'Добавить участника';

  @override
  String get callRoomInviteSearch => 'Имя, телефон или Tezkor Himoya ID';

  @override
  String get callRoomInviteStart =>
      'Кого пригласить? Введите имя, телефон или Tezkor Himoya ID.';

  @override
  String get callRoomInviteEmpty => 'Никто не найден';

  @override
  String get callRoomInviteSend => 'Отправить приглашение';

  @override
  String callRoomInviteSendN(int n) {
    return 'Отправить приглашение · $n';
  }

  @override
  String get callRoomInviteSent => 'Приглашение отправлено';

  @override
  String get callRoomInviteFailed => 'Приглашение не отправлено';

  @override
  String callRoomInviteFailedN(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n приглашения не отправлены',
      many: '$n приглашений не отправлено',
      few: '$n приглашения не отправлены',
      one: '$n приглашение не отправлено',
    );
    return '$_temp0';
  }

  @override
  String get callRoomRoleClient => 'Ваш клиент';

  @override
  String get callRoomRoleAdvokat => 'Адвокат';

  @override
  String get callRoomRoleYurist => 'Юрист';

  @override
  String get callRoomRoleOperator => 'Сотрудник Tezkor Himoya';

  @override
  String get callRoomChatTitle => 'Чат встречи';

  @override
  String get callRoomChatEmpty =>
      'Сообщений пока нет. Пишите прямо во встрече.';

  @override
  String get callRoomChatHint => 'Напишите сообщение…';

  @override
  String get callRoomChatContacts =>
      'Контактные данные (телефон, почта, ссылки, Telegram) отправлять нельзя. Общение только внутри Tezkor Himoya.';

  @override
  String get callRoomChatFailed =>
      'Сообщение не отправлено. Попробуйте ещё раз.';

  @override
  String get callRoomRoomChat => 'Открыть чат комнаты';

  @override
  String get callRoomRoomChatHint => 'Файлы и история переписки сохраняются';

  @override
  String callRoomUnread(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n новых сообщения',
      many: '$n новых сообщений',
      few: '$n новых сообщения',
      one: '$n новое сообщение',
    );
    return '$_temp0';
  }

  @override
  String get callsTitle => 'Звонок';

  @override
  String get callsSomeone => 'Кто-то';

  @override
  String get callsIncomingAudio => 'Входящий звонок';

  @override
  String get callsIncomingVideo => 'Входящий видеозвонок';

  @override
  String get callsIncomingMeet => 'Приглашение на видеовстречу';

  @override
  String get callsIncomingMeetAudio => 'Приглашение на аудиовстречу';

  @override
  String get callsAccept => 'Принять';

  @override
  String get callsDecline => 'Отклонить';

  @override
  String get callsConnecting => 'Соединение…';

  @override
  String get callsRinging => 'Вызов…';

  @override
  String get callsWaitingOthers => 'Ожидаем остальных участников…';

  @override
  String get callsLive => 'На связи';

  @override
  String get callsReconnecting => 'Восстанавливаем связь…';

  @override
  String get callsEnded => 'Звонок завершён';

  @override
  String get callsError => 'Проблема соединения';

  @override
  String get callsMicMute => 'Выключить микрофон';

  @override
  String get callsMicUnmute => 'Включить микрофон';

  @override
  String get callsCamOn => 'Включить камеру';

  @override
  String get callsCamOff => 'Выключить камеру';

  @override
  String get callsCamUpgrade => 'Включить видео';

  @override
  String get callsSwitchCam => 'Сменить камеру';

  @override
  String get callsSpeakerOn => 'Включить громкую связь';

  @override
  String get callsSpeakerOff => 'Выключить громкую связь';

  @override
  String get callsEnd => 'Завершить';

  @override
  String get callsEndConfirm => 'Завершить звонок?';

  @override
  String get callsMicDenied =>
      'Доступ к микрофону не разрешён. Включите микрофон для Tezkor Himoya в настройках телефона.';

  @override
  String get callsCamDenied =>
      'Доступ к камере не разрешён. Включите камеру для Tezkor Himoya в настройках телефона.';

  @override
  String get callsMicOff => 'Микрофон выключен';

  @override
  String callsDeclinedBy(String name) {
    return '$name отклонил(а) звонок';
  }

  @override
  String callsEmptyEnding(int s) {
    return 'Собеседник вышел. Встреча завершится через $s с';
  }

  @override
  String get callsYou => 'Вы';

  @override
  String get callsModeAudio => 'Аудио';

  @override
  String get callsModeVideo => 'Видео';

  @override
  String get callsUpgradedToVideo => 'Звонок переключён в видеорежим.';

  @override
  String get callsCamOffState => 'Камера выключена';

  @override
  String callsNoAnswer(String name) {
    return '$name отклонил(а) звонок. Завершите звонок и попробуйте позже или напишите в чат.';
  }

  @override
  String get callsPaused =>
      'Встреча приостановлена, время не идёт. Микрофон и камера включатся снова, когда встреча продолжится.';

  @override
  String get callsResumed => 'Встреча продолжается.';

  @override
  String get callsMutedByHost => 'Организатор отключил ваш микрофон';

  @override
  String get callsLiveAudio => 'Аудиозвонок';

  @override
  String get callsLiveVideo => 'Видеозвонок';

  @override
  String get callsDropped =>
      'Связь прервалась. Звонок ещё идёт, можно подключиться снова.';

  @override
  String get callsBackToCall => 'Вернуться к звонку';

  @override
  String callsBackToCallTime(String time) {
    return 'Вернуться к звонку · $time';
  }

  @override
  String get callsKindAudio => 'Tezkor Himoya · аудиозвонок';

  @override
  String get callsKindVideo => 'Tezkor Himoya · видеозвонок';

  @override
  String get callsMessage => 'Сообщение';

  @override
  String get callsNoCamera => 'Без камеры';

  @override
  String get callsMute => 'Без звука';

  @override
  String get callsSpeaker => 'Динамик';

  @override
  String get callsAudioOut => 'Звук';

  @override
  String get callsChat => 'Чат';

  @override
  String get callsMinimize => 'Свернуть';

  @override
  String callsEndedTime(String time) {
    return 'Звонок завершён · $time';
  }

  @override
  String get callsNoReply => 'Нет ответа';

  @override
  String get callsRejected => 'Отклонено';

  @override
  String get callsLost => 'Связь прервалась';

  @override
  String get callsCantConnect => 'Не удалось подключиться';

  @override
  String get callsReconnect => 'Подключиться снова';

  @override
  String get callsReconnectingHint => 'Звонок не прервался, подождите';

  @override
  String get callsRouteTitle => 'Куда выводить звук?';

  @override
  String get callsRouteHeadset => 'Наушники';

  @override
  String get callsEndsCurrent => 'текущий завершится';

  @override
  String callsJoined(String name) {
    return '$name теперь в звонке';
  }

  @override
  String callsLeft(String name) {
    return '$name больше не в звонке';
  }

  @override
  String get callsDroppedHint => 'Звонок ещё идёт, можно подключиться снова.';

  @override
  String get callsUnlock => 'Разблокировать';

  @override
  String get callsReplyTitle => 'Ответить сообщением';

  @override
  String get callsReplyHint => 'Звонок будет отклонён, сообщение уйдёт в чат';

  @override
  String get callsReplyBusy => 'Не могу сейчас говорить.';

  @override
  String get callsReplyLater => 'Перезвоню позже.';

  @override
  String get callsReplyWrite => 'Напишите, пожалуйста, в чат.';

  @override
  String get callsReplyCustom => 'Другое сообщение…';

  @override
  String get chatTitle => 'Сообщения';

  @override
  String get chatRoomTitle => 'Приватный чат';

  @override
  String get chatSecured => 'Защищено Tezkor Himoya';

  @override
  String get chatConnecting => 'Подключение…';

  @override
  String get chatReconnecting => 'Переподключение…';

  @override
  String chatParticipants(int count) {
    return 'Участников: $count';
  }

  @override
  String get chatSearchHint => 'Поиск чата';

  @override
  String get chatFilterAll => 'Все';

  @override
  String get chatFilterUnread => 'Непрочитанные';

  @override
  String get chatListNoMatch =>
      'Ничего не найдено. Попробуйте другое имя или номер.';

  @override
  String get chatUnreadEmpty => 'Непрочитанных нет. Все разговоры прочитаны.';

  @override
  String get chatNoMessages => 'Сообщений пока нет';

  @override
  String get chatOpenToRead => 'Откройте чат, чтобы прочитать';

  @override
  String get chatHiddenMessage => 'Скрытое сообщение';

  @override
  String get chatYouPrefix => 'Вы:';

  @override
  String chatRoomFallback(int n) {
    return 'Чат #$n';
  }

  @override
  String chatUnreadCount(int n) {
    return 'Непрочитанных: $n';
  }

  @override
  String get chatToday => 'Сегодня';

  @override
  String get chatYesterday => 'Вчера';

  @override
  String get chatVoiceNote => 'Голосовое сообщение';

  @override
  String get chatCallStarted => 'Начался видеозвонок';

  @override
  String get chatFileGeneric => 'Файл';

  @override
  String get chatImageGeneric => 'Фото';

  @override
  String get chatPlaceholder => 'Напишите сообщение…';

  @override
  String get chatCaptionHint => 'Добавьте подпись (необязательно)…';

  @override
  String get chatSend => 'Отправить';

  @override
  String get chatSafetyNote =>
      'Обмен номерами, Telegram и внешними ссылками заблокирован. Держите всё в Tezkor Himoya.';

  @override
  String get chatAttach => 'Прикрепить файл';

  @override
  String get chatAttachMedia => 'Фото или видео';

  @override
  String get chatAttachDoc => 'Документ или файл';

  @override
  String get chatAttachSending => 'Отправляется…';

  @override
  String get chatAttachLoading => 'Загрузка…';

  @override
  String get chatAttachFailed =>
      'Не удалось отправить файл. Попробуйте ещё раз.';

  @override
  String chatAttachTooBig(int mb) {
    return 'Размер файла — не больше $mb МБ.';
  }

  @override
  String get chatAttachType =>
      'Такой файл отправить нельзя. Можно PDF, Word, Excel, текст, фото, аудио, видео MP4/MOV или ZIP.';

  @override
  String chatAttachQuota(String quota, String used) {
    return 'Место для файлов закончилось: занято $used из $quota.';
  }

  @override
  String get chatAttachBroken => 'Файл повреждён, его нельзя отправить.';

  @override
  String get chatAttachDownload => 'Скачать';

  @override
  String chatTrayTitle(int n) {
    return 'Готово файлов: $n';
  }

  @override
  String get chatTrayClear => 'Очистить';

  @override
  String get chatImageOpen => 'Открыть изображение';

  @override
  String get chatReply => 'Ответить';

  @override
  String chatReplyingTo(String name) {
    return 'Ответ: $name';
  }

  @override
  String get chatReplyCancel => 'Отменить ответ';

  @override
  String get chatCopy => 'Копировать';

  @override
  String get chatCopied => 'Текст скопирован';

  @override
  String get chatRetrySend => 'Отправить снова';

  @override
  String get chatDiscard => 'Убрать';

  @override
  String get chatSendFailed => 'Не отправлено';

  @override
  String get chatBlocked => 'Это сообщение заблокировано.';

  @override
  String get chatHiddenContent => 'Текст сообщения скрыт';

  @override
  String get chatHiddenQuote => 'Скрытое сообщение';

  @override
  String get chatUnknownSender => 'Участник';

  @override
  String get chatNoticeSystem => 'Системное сообщение';

  @override
  String get chatNoticeResult => 'Результат';

  @override
  String get chatFinished => 'Чат завершён. Новые сообщения отправлять нельзя';

  @override
  String get chatReadOnly =>
      'Чат закрыт. Историю можно читать, но новые сообщения, файлы и звонки недоступны';

  @override
  String get chatPrivateRoom => 'Этот чат вам недоступен';

  @override
  String get chatWsSessionExpired =>
      'Сессия истекла, сообщение не отправлено. Войдите снова.';

  @override
  String get chatWsForbidden =>
      'У вас нет прав отправлять сообщения в этот чат.';

  @override
  String get chatWsSendFailed => 'Сообщение не отправлено. Повторите попытку.';

  @override
  String get chatAudioCall => 'Аудиозвонок';

  @override
  String get chatVideoCall => 'Видеозвонок';

  @override
  String get chatCallFailed => 'Не удалось начать звонок. Попробуйте снова.';

  @override
  String get chatIncomingCall => 'Входящий звонок';

  @override
  String get chatCallJoin => 'Присоединиться';

  @override
  String get chatCallDismiss => 'Отклонить';

  @override
  String get chatCallLineStarted => 'Звонок начался';

  @override
  String get chatCallLineEnded => 'Звонок завершён';

  @override
  String get chatCallOver => 'Звонок уже завершён';

  @override
  String get chatCallMissed => 'Пропущенный звонок';

  @override
  String get chatCallBack => 'Перезвонить';

  @override
  String get chatCallAccept => 'Принять';

  @override
  String get chatCallNoAnswer => 'Без ответа';

  @override
  String chatCallMinutes(int n) {
    return '$n мин';
  }

  @override
  String chatCallSeconds(int n) {
    return '$n сек';
  }

  @override
  String get chatCancellationDiscussion => 'Обсуждение отмены';

  @override
  String get chatNotAvailable =>
      'Сообщения станут доступны после подтверждения вашего профиля.';

  @override
  String get chatRoleClient => 'Клиент';

  @override
  String get chatRoleSeller => 'Специалист';

  @override
  String get chatRoleAdvokat => 'Адвокат';

  @override
  String get chatRoleYurist => 'Юрист';

  @override
  String get chatRoleDuty => 'Дежурный адвокат';

  @override
  String get chatRoleOperator => 'Оператор';

  @override
  String get chatStatusClosed => 'Закрыт';

  @override
  String get chatKindUrgent => 'Срочный адвокат';

  @override
  String get chatKindOrder => 'Заказы';

  @override
  String get chatKindCase => 'Дела';

  @override
  String get chatKindOther => 'Другие';

  @override
  String get chatWorkId => 'Номер дела';

  @override
  String get chatServiceTrafficAccidentConsultation => 'Консультация по ДТП';

  @override
  String get chatServiceExpressVideoConsultation =>
      'Срочная юридическая консультация по видеосвязи';

  @override
  String get chatServiceVideoConsultation => 'Видеоконсультация с адвокатом';

  @override
  String get chatServiceChatConsultation => 'Консультация в чате';

  @override
  String get chatServiceSecondOpinionSingle => 'Второе мнение — один адвокат';

  @override
  String get chatServiceSecondOpinionGroup =>
      'Второе мнение — группа адвокатов';

  @override
  String get chatServiceUrgentConsultation => 'Срочная консультация';

  @override
  String get chatUrgentStatusOpenPool => 'В очереди';

  @override
  String get chatUrgentStatusClaimed => 'Взято в работу';

  @override
  String get chatUrgentStatusScheduled => 'Запланировано';

  @override
  String get chatUrgentStatusInProgress => 'В работе';

  @override
  String get chatUrgentStatusMeetingActive => 'Идёт встреча';

  @override
  String get chatUrgentStatusCompleted => 'Завершено';

  @override
  String get chatUrgentStatusCancelled => 'Отменено';

  @override
  String get chatUrgentStatusExpired => 'Истекло';

  @override
  String get chatComplete => 'Завершить чат';

  @override
  String get chatCompleteConfirm =>
      'Завершить чат? После завершения отправка новых сообщений будет недоступна.';

  @override
  String get chatCompleteSummary => 'Итог';

  @override
  String get chatCompleteSummaryHint => 'Групповая чат-консультация завершена.';

  @override
  String get chatCompleteSubmit => 'Завершить';

  @override
  String get chatCompletedOk => 'Чат завершён';

  @override
  String get chatCompleteFailed => 'Не удалось завершить чат';

  @override
  String get chatRateWork => 'Оцените работу';

  @override
  String get chatRateLead =>
      'Оставить оценку можно в течение 15 минут после завершения.';

  @override
  String get chatListEmptyTitle => 'Пока нет переписок';

  @override
  String get chatListEmptyText =>
      'Начните, заказав услугу или выбрав специалиста.';

  @override
  String get chatEmptyTitle => 'Начните разговор';

  @override
  String get chatEmptyText =>
      'Это начало вашего приватного защищённого разговора.';

  @override
  String get chatFindSpecialist => 'Найти специалиста';

  @override
  String get chatScrollDown => 'К последним сообщениям';

  @override
  String get chatCallEndCurrentTitle => 'Текущий звонок завершится';

  @override
  String get chatCallEndCurrentText =>
      'Одновременно возможен только один звонок. Если начать новый, текущий разговор завершится.';

  @override
  String get chatCallEndCurrentConfirm => 'Завершить и позвонить';

  @override
  String get chatMessageTitle => 'Сообщение';

  @override
  String get chatCompleteSummaryHelp =>
      'Необязательно. Итог останется у клиента как результат.';

  @override
  String get chatCompleteBusy => 'Завершаем…';

  @override
  String get chatMenuPin => 'Закрепить';

  @override
  String get chatMenuUnpin => 'Открепить';

  @override
  String get chatMenuMute => 'Без звука';

  @override
  String get chatMenuUnmute => 'Включить звук';

  @override
  String get chatMenuRead => 'Отметить прочитанным';

  @override
  String get chatMenuArchive => 'В архив';

  @override
  String get chatMenuUnarchive => 'Вернуть из архива';

  @override
  String get chatMenuDelete => 'Удалить чат';

  @override
  String get chatMenuSelect => 'Выбрать';

  @override
  String get chatSwipeMute => 'Без звука';

  @override
  String get chatSwipeUnmute => 'Со звуком';

  @override
  String get chatSwipeDelete => 'Удалить';

  @override
  String get chatSwipeArchive => 'Архив';

  @override
  String get chatSwipeUnarchive => 'Вернуть';

  @override
  String get chatSwipeRead => 'Прочитано';

  @override
  String get chatSwipePin => 'Закрепить';

  @override
  String get chatSwipeUnpin => 'Открепить';

  @override
  String get chatMuteTitle => 'Без звука';

  @override
  String get chatMuteLead =>
      'Новые сообщения из этого чата не увеличат общий счётчик. Чат останется в списке.';

  @override
  String get chatMuteHour => 'На 1 час';

  @override
  String get chatMute8h => 'На 8 часов';

  @override
  String get chatMuteDay => 'На 1 день';

  @override
  String get chatMuteForever => 'Навсегда';

  @override
  String get chatMuted => 'Звук чата выключен';

  @override
  String get chatUnmuted => 'Звук чата включён';

  @override
  String get chatPinFull => 'Можно закрепить не больше 5 чатов';

  @override
  String get chatArchived => 'Чат перенесён в архив';

  @override
  String get chatUnarchived => 'Чат возвращён из архива';

  @override
  String get chatUndo => 'Отменить';

  @override
  String get chatArchiveTitle => 'Архив';

  @override
  String get chatArchiveEmpty =>
      'Архив пуст. Смахните чат влево или зажмите его, чтобы перенести в архив.';

  @override
  String chatArchiveCount(int count) {
    return '$count чат(ов)';
  }

  @override
  String chatSelectedCount(int count) {
    return 'Выбрано: $count';
  }

  @override
  String get chatSelectDone => 'Готово';

  @override
  String get chatMarkedRead => 'Отмечено прочитанным';

  @override
  String get chatMenuDeleteForMe => 'Удалить у меня';

  @override
  String get chatDeleteMineTitle => 'Удалить сообщение?';

  @override
  String get chatMessageDeleted => 'Сообщение удалено';

  @override
  String get chatVoiceSlideCancel => 'Влево — отмена';

  @override
  String get chatVoiceHoldHint =>
      'Удерживайте кнопку, чтобы записать голосовое';

  @override
  String get chatMenuForward => 'Переслать в другой чат';

  @override
  String get chatMenuPinMessage => 'Закрепить сообщение';

  @override
  String get chatMenuUnpinMessage => 'Открепить';

  @override
  String get chatPinnedMessage => 'Закреплённое сообщение';

  @override
  String get chatForwardTitle => 'В какой чат переслать?';

  @override
  String get chatForwarded => 'Сообщение отправлено';

  @override
  String get chatForwardOpen => 'Открыть';

  @override
  String get chatForwardNone => 'Пересылать можно только текстовые сообщения';

  @override
  String get chatForwardNoRooms => 'Нет другого открытого чата для отправки';

  @override
  String chatSelectedMessages(int count) {
    return 'Выбрано: $count';
  }

  @override
  String chatDeleteMineTitleMany(int count) {
    return 'Удалить сообщения ($count)?';
  }

  @override
  String get chatEdited => 'изменено';

  @override
  String get chatMessageDeletedPlaceholder => 'Сообщение удалено';

  @override
  String get chatMenuEdit => 'Изменить';

  @override
  String get chatMenuDelete2 => 'Удалить';

  @override
  String get chatDeleteForEveryone => 'Удалить у всех';

  @override
  String get chatDeleteForMe => 'Удалить только у меня';

  @override
  String get chatDeleteChooseLead =>
      '«У всех» — собеседник тоже не увидит. «Только у меня» — сообщение скроется только у вас.';

  @override
  String get chatEditing => 'Редактирование';

  @override
  String get chatEditSaved => 'Сообщение изменено';

  @override
  String get chatEditFailed => 'Не удалось изменить';

  @override
  String get chatDeleteFailed => 'Не удалось удалить';

  @override
  String get chatTyping => 'печатает…';

  @override
  String chatTypingNamed(String name) {
    return '$name печатает…';
  }

  @override
  String get chatPresenceOnline => 'в сети';

  @override
  String chatPresenceSeenAt(String time) {
    return 'был(а) в $time';
  }

  @override
  String chatPresenceSeenYesterday(String time) {
    return 'был(а) вчера в $time';
  }

  @override
  String get chatPresenceRecently => 'был(а) недавно';

  @override
  String get chatPresenceThisWeek => 'был(а) на этой неделе';

  @override
  String get chatPresenceLongAgo => 'был(а) давно';

  @override
  String get chatAiSuggest => 'Варианты ответа TH AI';

  @override
  String get chatAiSuggestLoading => 'TH AI готовит варианты ответа…';

  @override
  String get chatAiSuggestHint =>
      'Выберите вариант — он появится в поле ввода, отредактируйте и отправьте.';

  @override
  String get chatAiSuggestClose => 'Закрыть';

  @override
  String get chatAttachRecents => 'Недавние';

  @override
  String get chatAttachGallery => 'Галерея';

  @override
  String get chatAttachFile => 'Файл';

  @override
  String get chatAttachScanShort => 'Сканер';

  @override
  String get chatAttachAskDoc => 'Запросить документ';

  @override
  String chatAttachSendN(int n) {
    return 'Отправить · $n';
  }

  @override
  String get chatAttachNoAccessTitle => 'Нет доступа к фото';

  @override
  String get chatAttachNoAccessText =>
      'Чтобы отправить фото, разрешите доступ к галерее в Настройках.';

  @override
  String get chatAttachOpenGallery => 'Открыть галерею';

  @override
  String get chatAttachMorePhotos => 'Выбрать ещё фото';

  @override
  String get chatAttachEmpty => 'В галерее нет фото';

  @override
  String chatAttachLimit(int n) {
    return 'За раз не больше $n';
  }

  @override
  String get chatAttachSelected => 'Выбрано';

  @override
  String get chatProfileOpen => 'О собеседнике';

  @override
  String get chatProfileCall => 'Звонок';

  @override
  String get chatProfileVideo => 'Видео';

  @override
  String get chatProfileMore => 'Ещё';

  @override
  String get chatProfileRole => 'Кто';

  @override
  String get chatProfileOrder => 'Заказ';

  @override
  String get chatProfileRequest => 'Запрос';

  @override
  String get chatProfileSecurity => 'Безопасность';

  @override
  String get chatProfileSecuredNote =>
      'Номера телефонов и ссылки в чате не отправляются';

  @override
  String get chatProfileFinished => 'Чат завершён';

  @override
  String get chatProfileLawyerPage => 'Открыть профиль';

  @override
  String get chatProfileClientCard => 'Карточка клиента';

  @override
  String get chatProfileMembers => 'Участники';

  @override
  String get chatProfileYouTag => 'вы';

  @override
  String get chatSharedMedia => 'Медиа';

  @override
  String get chatSharedFiles => 'Файлы';

  @override
  String get chatSharedVoice => 'Голосовые';

  @override
  String get chatSharedEmpty => 'В этом чате пока нет фото, файлов и голосовых';

  @override
  String get chatSearchInChat => 'Поиск в чате';

  @override
  String chatSearchCount(int index, int count) {
    return '$index из $count';
  }

  @override
  String get chatSearchNone => 'Ничего не найдено';

  @override
  String get chatSearchOlder => 'Раньше';

  @override
  String get chatSearchNewer => 'Позже';

  @override
  String get chatProfileCase => 'ДЕЛО';

  @override
  String get chatAttachMyDocs => 'Мои документы';

  @override
  String get chatMyDocsLead =>
      'Выберите документ. Он добавится к сообщению перед отправкой.';

  @override
  String get chatMyDocsScans => 'Сканы';

  @override
  String get chatMyDocsFiles => 'Мои файлы';

  @override
  String get chatMyDocsLegal => 'Мои юридические документы';

  @override
  String get chatMyDocsEmpty => 'Документов пока нет';

  @override
  String get chatMyDocsEmptyText =>
      'Здесь появятся ваши сканы и документы в Tezkor Himoya.';

  @override
  String get chatMyDocsLoadError => 'Не удалось загрузить документы';

  @override
  String get chatMyDocsFetchError =>
      'Не удалось получить файл. Попробуйте ещё раз.';

  @override
  String get chatToolsCamera => 'Камера';

  @override
  String get chatToolsScan => 'Сканировать документ';

  @override
  String get chatToolsScanFile => 'Скан документа';

  @override
  String get chatToolsCameraDeniedTitle => 'Нет доступа к камере';

  @override
  String get chatToolsCameraDeniedText =>
      'Чтобы сделать фото, разрешите приложению Tezkor Himoya доступ к камере в настройках телефона.';

  @override
  String get chatToolsNoCamera => 'На этом телефоне нет камеры';

  @override
  String get chatToolsMenu => 'Действия с чатом';

  @override
  String get chatToolsAutoDelete => 'Автоудаление';

  @override
  String get chatToolsTtlOff => 'Выключено';

  @override
  String get chatToolsTtl24h => '24 часа';

  @override
  String get chatToolsTtl7d => '7 дней';

  @override
  String get chatToolsTtl30d => '30 дней';

  @override
  String get chatToolsTtlOffDone => 'Автоудаление выключено';

  @override
  String get chatToolsTtl24hDone => 'Сообщения будут удаляться через 24 часа';

  @override
  String get chatToolsTtl7dDone => 'Сообщения будут удаляться через 7 дней';

  @override
  String get chatToolsTtl30dDone => 'Сообщения будут удаляться через 30 дней';

  @override
  String get chatToolsSettingsFailed => 'Не удалось сохранить настройку';

  @override
  String get chatToolsDelete => 'Удалить чат';

  @override
  String get chatToolsDeleteTitle => 'Удалить чат?';

  @override
  String get chatToolsDeleteText =>
      'Чат исчезнет из вашего списка. Сообщения 30 дней хранятся в архиве.';

  @override
  String get chatToolsDeleted => 'Чат удалён';

  @override
  String get chatToolsDeleteFailed => 'Не удалось удалить чат';

  @override
  String chatToolsNewMessages(int count) {
    return 'Новых: $count';
  }

  @override
  String get chatToolsQuoteOpen => 'Перейти к исходному сообщению';

  @override
  String get chatToolsQuoteMissing =>
      'Исходное сообщение не найдено. Возможно, его удалили';

  @override
  String get commonAppName => 'Tezkor Himoya';

  @override
  String get commonRetry => 'Повторить';

  @override
  String get commonCancel => 'Отмена';

  @override
  String get commonConfirm => 'Подтвердить';

  @override
  String get commonSave => 'Сохранить';

  @override
  String get commonClose => 'Закрыть';

  @override
  String get commonBack => 'Назад';

  @override
  String get commonNext => 'Далее';

  @override
  String get commonDone => 'Готово';

  @override
  String get commonContinue => 'Продолжить';

  @override
  String get commonSend => 'Отправить';

  @override
  String get commonDelete => 'Удалить';

  @override
  String get commonEdit => 'Изменить';

  @override
  String get commonAdd => 'Добавить';

  @override
  String get commonSearch => 'Поиск';

  @override
  String get commonFilter => 'Фильтр';

  @override
  String get commonApply => 'Применить';

  @override
  String get commonReset => 'Сбросить';

  @override
  String get commonAll => 'Все';

  @override
  String get commonYes => 'Да';

  @override
  String get commonNo => 'Нет';

  @override
  String get commonOk => 'Хорошо';

  @override
  String get commonLoading => 'Загрузка…';

  @override
  String get commonLoadMore => 'Загрузить ещё';

  @override
  String get commonEmpty => 'Ничего не найдено';

  @override
  String get commonNone => 'Нет';

  @override
  String get commonUntitled => 'Без названия';

  @override
  String get commonRequired => 'Заполните это поле';

  @override
  String get commonCopy => 'Копировать';

  @override
  String get commonCopied => 'Скопировано';

  @override
  String get commonDetails => 'Подробнее';

  @override
  String get commonOpen => 'Открыть';

  @override
  String get commonDownload => 'Скачать';

  @override
  String get commonAttachFile => 'Прикрепить файл';

  @override
  String get commonFile => 'Файл';

  @override
  String get commonPhone => 'Номер телефона';

  @override
  String get commonPassword => 'Пароль';

  @override
  String get commonPhoneInvalid => 'Введите номер полностью (9 цифр)';

  @override
  String get commonPasswordTooShort =>
      'Пароль должен содержать не менее 8 символов';

  @override
  String get commonOffline =>
      'Телефон не подключён к интернету. Включите Wi‑Fi или мобильный интернет и попробуйте снова.';

  @override
  String get commonOfflineTitle => 'Нет подключения к интернету';

  @override
  String get commonServerError => 'Произошла ошибка. Попробуйте ещё раз.';

  @override
  String get commonServiceUnavailable =>
      'Сервис временно недоступен. Повторите попытку чуть позже.';

  @override
  String get commonRateLimited =>
      'Слишком много попыток. Повторите чуть позже.';

  @override
  String get commonForbidden => 'Нет прав для этого действия.';

  @override
  String get commonNotFound => 'Данные не найдены.';

  @override
  String get commonConflict => 'Статус изменился, данные обновлены.';

  @override
  String get commonLoginRequired => 'Войдите в систему, чтобы продолжить.';

  @override
  String get commonFileTooBig => 'Файл больше допустимого размера.';

  @override
  String get commonUnsupportedFile =>
      'Тип файла не поддерживается или файл повреждён.';

  @override
  String get commonContactBlocked =>
      'Нельзя указывать контакты вне платформы. Продолжайте общение внутри системы.';

  @override
  String commonRequestId(String id) {
    return 'ID запроса: $id';
  }

  @override
  String get commonAccessChanged =>
      'Ваши права изменились. Недоступные действия скрыты.';

  @override
  String get commonPageClosed => 'Этот раздел закрыт для вашего аккаунта.';

  @override
  String get commonSessionExpired =>
      'Сессия завершена из-за долгого бездействия. Войдите снова.';

  @override
  String get commonOtpChannelUnavailable =>
      'Не удалось отправить код подтверждения: выбранный способ временно недоступен. Повторите попытку чуть позже.';

  @override
  String get commonPaymentRequired =>
      'Чтобы продолжить, нужна оплата или тариф.';

  @override
  String commonWaitSeconds(int seconds) {
    return 'Повторите через $seconds сек.';
  }

  @override
  String get commonOpenFailed => 'Не удалось открыть файл.';

  @override
  String get commonLinkFailed => 'Не удалось открыть ссылку.';

  @override
  String get commonDiscardTitle => 'Не сохранять изменения?';

  @override
  String get commonDiscardText => 'Введённые данные не будут сохранены.';

  @override
  String get commonDiscardConfirm => 'Закрыть без сохранения';

  @override
  String get commonDiscardCancel => 'Продолжить';

  @override
  String get commonVerified => 'Проверен';

  @override
  String get commonStatusActive => 'Активно';

  @override
  String get commonStatusCompleted => 'Завершено';

  @override
  String get commonStatusCancelled => 'Отменено';

  @override
  String get commonStatusPending => 'Ожидание';

  @override
  String get commonErrCategoryNotFound =>
      'Эта категория больше недоступна. Выберите другую.';

  @override
  String get commonErrSubcategoryNotFound =>
      'Эта подкатегория больше недоступна. Выберите другую.';

  @override
  String get commonErrSubcategoryMismatch =>
      'Эта подкатегория относится к другой категории. Выберите подкатегорию заново.';

  @override
  String get commonErrExperienceDatesInvalid =>
      'Дата окончания не может быть раньше даты начала.';

  @override
  String get commonErrExperienceFutureDate => 'Дата не может быть в будущем.';

  @override
  String get commonErrEvidenceTooLarge =>
      'Файл больше 20 МБ. Выберите файл поменьше.';

  @override
  String get commonErrEvidenceType =>
      'Такой тип файла не принимается. Загрузите PDF, JPEG, PNG, WebP, DOC или DOCX.';

  @override
  String get commonUseWebTitle => 'Используйте веб-сайт';

  @override
  String get commonLanguageUz => 'O\'zbekcha';

  @override
  String get commonLanguageRu => 'Русский';

  @override
  String get commonLanguageEn => 'English';

  @override
  String get commonLanguage => 'Язык приложения';

  @override
  String get commonMenu => 'Меню';

  @override
  String get commonSupport => 'Поддержка';

  @override
  String commonUserId(String id) {
    return 'ID $id';
  }

  @override
  String get commonMenuDocuments => 'Составить документ';

  @override
  String get commonMenuServicesGroup => 'Услуги';

  @override
  String get commonMenuAccountGroup => 'Аккаунт';

  @override
  String get commonMenuHelpGroup => 'Помощь и документы';

  @override
  String commonAppVersion(String version) {
    return 'Версия $version';
  }

  @override
  String get commonClickTitle => 'Оплата через Click';

  @override
  String get commonClickPay => 'Оплатить в Click';

  @override
  String get commonClickReopen => 'Открыть Click снова';

  @override
  String get commonClickCheck => 'Проверить статус';

  @override
  String get commonClickReady => 'Счёт готов. Откройте Click для оплаты.';

  @override
  String get commonClickWaitTitle => 'Ожидаем подтверждения оплаты';

  @override
  String get commonClickWaitText =>
      'Завершите оплату на открывшейся странице Click. Как только оплата подтвердится, это появится здесь.';

  @override
  String get commonClickPaid => 'Оплата получена';

  @override
  String get commonClickErrNotFound =>
      'Платёж не найден. Статус заказа обновлён.';

  @override
  String get commonClickRestorePending => 'Оплата ещё не подтверждена';

  @override
  String get commonClickReceipt => 'Открыть чек';

  @override
  String get commonClickExpiredTitle => 'Ссылка на оплату устарела';

  @override
  String get commonClickExpiredText =>
      'Получите новую ссылку. Заказ сохранится.';

  @override
  String get commonClickRenew => 'Получить новую ссылку';

  @override
  String get commonClickCancelled => 'Оплата отменена';

  @override
  String get commonClickFailed => 'Оплата не прошла';

  @override
  String get commonClickRefunded => 'Деньги возвращены';

  @override
  String get commonClickPartlyRefunded => 'Часть денег возвращена';

  @override
  String get commonPayLapsedTitle => 'Срок оплаты истёк';

  @override
  String get commonPayLapsedText =>
      'Оплата не поступила в течение 48 часов. Откройте новую оплату.';

  @override
  String get commonPayLapsedAction => 'Новая оплата';

  @override
  String get commonPayLapsedClosed =>
      'Заказ закрыт. Новую оплату открыть нельзя.';

  @override
  String get commonClickTimeout =>
      'Подтверждения пока нет. Если вы оплатили в Click, проверьте статус.';

  @override
  String get commonClickLinkFailed =>
      'Не удалось открыть страницу оплаты. Попробуйте ещё раз.';

  @override
  String get commonClickErrUnavailable =>
      'Click временно недоступен. Повторите попытку позже.';

  @override
  String get commonClickErrRejected =>
      'Click не принял счёт. Попробуйте ещё раз.';

  @override
  String get commonClickErrNotConfigured => 'Click сейчас недоступен.';

  @override
  String get commonClickErrStatusChanged => 'Статус оплаты обновлён.';

  @override
  String get commonClickErrCurrency => 'Оплата возможна только в сумах.';

  @override
  String get commonClickReceiptFailed => 'Не удалось открыть чек.';

  @override
  String get commonAtmosTitle => 'Оплата через ATMOS';

  @override
  String get commonAtmosPay => 'Оплатить через ATMOS';

  @override
  String get commonAtmosReopen => 'Открыть ATMOS снова';

  @override
  String get commonAtmosReady =>
      'Счёт готов. Откройте страницу ATMOS для оплаты.';

  @override
  String get commonAtmosWaitText =>
      'Завершите оплату на открывшейся странице ATMOS. Как только оплата подтвердится, это появится здесь.';

  @override
  String get commonAtmosErrUnavailable =>
      'ATMOS временно недоступен. Повторите попытку позже.';

  @override
  String get commonAtmosErrRejected =>
      'ATMOS не принял счёт. Попробуйте ещё раз.';

  @override
  String get commonAtmosErrNotConfigured => 'ATMOS сейчас недоступен.';

  @override
  String get commonPayErrUrlRejected =>
      'Страница оплаты не прошла проверку и не была открыта. Напишите в поддержку.';

  @override
  String get commonPayErrFiscal =>
      'В данных платежа ошибка. Напишите в поддержку.';

  @override
  String get commonErrPaymentProvider =>
      'Оплатить можно только через Click или ATMOS. Попробуйте ещё раз.';

  @override
  String get commonErrSosMinutesOver =>
      'Минуты срочной помощи закончились. Они обновляются каждые 30 дней с начала тарифа.';

  @override
  String commonErrSosMinutesOverOn(String date) {
    return 'Минуты срочной помощи закончились. Они обновятся $date.';
  }

  @override
  String get commonErrPeopleSearchClosed =>
      'Поиск людей закрыт для вашего аккаунта.';

  @override
  String get commonErrCallNeedsPaidOrder =>
      'Звонки и встречи доступны только в чате оплаченного активного заказа. В них участвует только клиент этого заказа.';

  @override
  String get commonErrInviteOrderClientOnly =>
      'Пригласить можно только клиента этого заказа.';

  @override
  String get commonErrRegionInvalid => 'Выберите область из списка ещё раз.';

  @override
  String get commonErrReferralInvalid => 'Такой код приглашения не найден.';

  @override
  String get commonReceiptTitle => 'Чек об оплате';

  @override
  String commonReceiptPaidWith(String amount, String method) {
    return '$amount · оплачено через $method';
  }

  @override
  String get commonReceiptPdf => 'Официальный чек (PDF)';

  @override
  String get commonReceiptAgain => 'Напечатать снова';

  @override
  String get commonReceiptDone => 'Готово';

  @override
  String get commonReceiptKind => 'Чек об оплате';

  @override
  String get commonReceiptNumber => 'Чек';

  @override
  String get commonReceiptDate => 'Дата';

  @override
  String get commonReceiptOrder => 'Заказ';

  @override
  String get commonReceiptMethod => 'Оплата';

  @override
  String get commonReceiptMethodCard => 'Карта';

  @override
  String get commonReceiptAmount => 'Сумма';

  @override
  String get commonReceiptTotal => 'Итого';

  @override
  String get commonReceiptStatus => 'Статус';

  @override
  String get commonReceiptApproved => 'Подтверждено';

  @override
  String get commonReceiptStamp => 'ОПЛАЧЕНО';

  @override
  String get commonReceiptThanks => 'Спасибо, что выбрали Tezkor Himoya!';

  @override
  String get commonReceiptForPlan => 'Оплата тарифа';

  @override
  String get commonReceiptForChat => 'Личный чат';

  @override
  String get commonReceiptForDocument => 'Подготовка документа';

  @override
  String get commonReceiptForService => 'Юридическая услуга';

  @override
  String get commonReceiptForPayment => 'Платёж';

  @override
  String get commonImageEditDone => 'Готово';

  @override
  String get commonImageEditUndo => 'Отменить';

  @override
  String get commonImageEditRedo => 'Повторить';

  @override
  String get commonImageEditCrop => 'Обрезать';

  @override
  String get commonImageEditRotate => 'Повернуть';

  @override
  String get commonImageEditDraw => 'Рисовать';

  @override
  String get commonImageEditRedact => 'Скрыть';

  @override
  String get commonImageEditFailed => 'Не удалось изменить фото';

  @override
  String get commonImageEditAction => 'Изменить';

  @override
  String get commonProAiSubscription =>
      'Эта возможность работает с подпиской TH AI.';

  @override
  String get commonProAiApproval =>
      'Эта возможность для подтверждённых адвокатов и юристов.';

  @override
  String get commonProAiReadOnly =>
      'Чат завершён. Новые варианты не готовятся.';

  @override
  String get commonProAiMessage =>
      'Для этого сообщения нельзя подготовить варианты.';

  @override
  String get commonProAiOrder => 'Заказ не найден.';

  @override
  String get commonProAiInvalid =>
      'Не удалось выполнить запрос. Обновите приложение.';

  @override
  String get commonProAiFailed =>
      'TH AI сейчас не ответил. Попробуйте ещё раз.';

  @override
  String get commonProAiPlans => 'Выбрать тариф';

  @override
  String get commonProcessing => 'Отправляем…';

  @override
  String get commonDoneTitle => 'Готово!';

  @override
  String get commonDoneNice => 'Отлично!';

  @override
  String commonNumberCopy(String number) {
    return 'Номер: $number. Скопировать';
  }

  @override
  String get commonErrUrgentCallActive =>
      'У вас уже идёт звонок. Завершите его, а затем отправьте новый запрос.';

  @override
  String commonErrUrgentTooMany(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Слишком много запросов. Попробуйте снова через $minutes минуты.',
      many: 'Слишком много запросов. Попробуйте снова через $minutes минут.',
      few: 'Слишком много запросов. Попробуйте снова через $minutes минуты.',
      one: 'Слишком много запросов. Попробуйте снова через $minutes минуту.',
    );
    return '$_temp0';
  }

  @override
  String get commonErrFamilySeats =>
      'Места для членов семьи в вашем тарифе закончились.';

  @override
  String get commonErrRecordingActive =>
      'Во время записи разрешение изменить нельзя.';

  @override
  String get commonErrDocPlan => 'Для работы с этим документом нужен тариф.';

  @override
  String get coreKitReadMore => 'Подробнее';

  @override
  String get coreKitReadLess => 'Свернуть';

  @override
  String coreKitNowAt(String time) {
    return 'сейчас $time';
  }

  @override
  String get coreKitStepDone => 'выполнено';

  @override
  String get coreKitStepCurrent => 'текущий шаг';

  @override
  String get coreKitHour => 'Час';

  @override
  String get coreKitMinute => 'Минута';

  @override
  String get coreKitDay => 'День';

  @override
  String get coreKitMonth => 'Месяц';

  @override
  String get coreKitYear => 'Год';

  @override
  String get coreKitMonths =>
      'Январь,Февраль,Март,Апрель,Май,Июнь,Июль,Август,Сентябрь,Октябрь,Ноябрь,Декабрь';

  @override
  String devicesAppVersion(String version) {
    return 'Приложение $version';
  }

  @override
  String get devicesRename => 'Переименовать';

  @override
  String get devicesSignOut => 'Выйти на устройстве';

  @override
  String get devicesSignOutSelf => 'Выйти на этом устройстве';

  @override
  String get devicesSignOutSelfTitle => 'Выйти на этом устройстве?';

  @override
  String get devicesNotMe => 'Это не я';

  @override
  String get devicesNotMeHint =>
      'Устройство будет отключено, затем смените пароль';

  @override
  String get devicesNotMeTitle => 'Это не ваше устройство?';

  @override
  String get devicesNotMeText =>
      'Устройство сразу выйдет из вашего аккаунта. Затем смените пароль. Так с него не смогут войти снова.';

  @override
  String get devicesNotMeDone => 'Устройство отключено. Теперь смените пароль.';

  @override
  String get devicesNotMeCurrent =>
      'Это устройство, которым вы пользуетесь. Чтобы выйти, выберите «Выйти на этом устройстве».';

  @override
  String get devicesRenameTitle => 'Название устройства';

  @override
  String get devicesRenameLead => 'Дайте устройству понятное вам название.';

  @override
  String get devicesRenameLabel => 'Название';

  @override
  String get devicesRenameHelper =>
      'Если оставить поле пустым, вернётся автоматическое название.';

  @override
  String get devicesPwTitle => 'Смена пароля';

  @override
  String get devicesPwLead => 'Сначала введите текущий пароль, затем новый.';

  @override
  String get devicesPwStepPassword => 'Пароль';

  @override
  String get devicesPwStepCode => 'Код';

  @override
  String get devicesPwCurrent => 'Текущий пароль';

  @override
  String get devicesPwNew => 'Новый пароль';

  @override
  String get devicesPwRepeat => 'Повторите новый пароль';

  @override
  String get devicesPwSignOutOthers => 'Другие устройства';

  @override
  String get devicesPwSignOutOthersHint => 'Сеанс на них завершится';

  @override
  String get devicesPwShow => 'Показать пароль';

  @override
  String get devicesPwHide => 'Скрыть пароль';

  @override
  String get devicesPwSame => 'Новый пароль должен отличаться от текущего';

  @override
  String get devicesPwCurrentInvalid => 'Неверный текущий пароль';

  @override
  String get devicesPwSave => 'Сменить пароль';

  @override
  String get devicesPwDone => 'Пароль изменён';

  @override
  String devicesPwDoneOthers(int count) {
    return 'Пароль изменён. Отключено других устройств: $count.';
  }

  @override
  String get devicesStepUpTotp =>
      'Введите 6-значный код из приложения Authenticator.';

  @override
  String devicesStepUpSent(String method) {
    return 'Код отправлен через $method. После ввода кода пароль обновится.';
  }

  @override
  String get devicesStepUpSentPlain =>
      'Код отправлен. После ввода кода пароль обновится.';

  @override
  String get devicesStepUpInvalid =>
      'Неверный код. Проверьте и попробуйте снова.';

  @override
  String get devicesTypePhone => 'Телефон';

  @override
  String get devicesTypeTablet => 'Планшет';

  @override
  String get devicesTypeDesktop => 'Компьютер';

  @override
  String get devicesActiveNow => 'Активно сейчас';

  @override
  String get docFilesPdf => 'PDF';

  @override
  String get docFilesWord => 'Документ Word';

  @override
  String get docFilesUntitled => 'Документ';

  @override
  String get docFilesShare => 'Поделиться';

  @override
  String get docFilesShareFailed => 'Не удалось открыть окно «Поделиться».';

  @override
  String get docFiltersCategory => 'Направление';

  @override
  String docFiltersValue(String name, String value) {
    return '$name: $value';
  }

  @override
  String get docRequestsAsk => 'Запросить документ';

  @override
  String get docRequestsAskTitle => 'Запросить документ у клиента';

  @override
  String docRequestsAskLead(String name) {
    return '$name получит уведомление в приложении и отправит документ сканом или файлом.';
  }

  @override
  String get docRequestsClient => 'Клиент';

  @override
  String get docRequestsWhich => 'Какой документ нужен?';

  @override
  String get docRequestsPickType => 'Выберите документ';

  @override
  String get docRequestsPresetPassport => 'Копия паспорта';

  @override
  String get docRequestsPresetLease => 'Договор аренды';

  @override
  String get docRequestsPresetEmployment => 'Трудовой договор';

  @override
  String get docRequestsPresetCourt => 'Решение суда';

  @override
  String get docRequestsPresetOther => 'Другой документ';

  @override
  String get docRequestsTitleLabel => 'Название';

  @override
  String get docRequestsTitleHint => 'Например: свидетельство о браке';

  @override
  String get docRequestsTitleRequired => 'Укажите название документа';

  @override
  String get docRequestsNoteLabel => 'Комментарий';

  @override
  String get docRequestsNoteHelper =>
      'Необязательно. Клиент увидит его вместе с запросом.';

  @override
  String get docRequestsNoteHint =>
      'Например: чтобы были чётко видны обе стороны';

  @override
  String get docRequestsAlreadyAsked =>
      'Этот документ уже запрошен, клиент ещё не отправил';

  @override
  String get docRequestsAskAgain => 'Запросить снова';

  @override
  String get docRequestsSend => 'Отправить запрос';

  @override
  String get docRequestsSent => 'Запрос отправлен';

  @override
  String get docRequestsSentLead =>
      'Когда клиент отправит документ, здесь появится «Отправлен».';

  @override
  String get docRequestsSectionTitle => 'Документы клиента';

  @override
  String get docRequestsSectionEmpty =>
      'Запрашивайте у клиента паспорт, договор и другие документы здесь.';

  @override
  String get docRequestsSectionNone => 'Пока не запрашивали';

  @override
  String get docRequestsSheetEmptyTitle => 'Документы ещё не запрашивали';

  @override
  String get docRequestsSheetEmptyText =>
      'Здесь появятся документы, запрошенные у клиента.';

  @override
  String docRequestsSummaryWaiting(int count) {
    return 'Ожидают: $count';
  }

  @override
  String docRequestsSummarySent(int count) {
    return 'Отправлено: $count';
  }

  @override
  String get docRequestsAll => 'Все';

  @override
  String get docRequestsSellerMenu => 'Документы от клиентов';

  @override
  String get docRequestsFilterPending => 'Ожидают';

  @override
  String get docRequestsFilterSent => 'Отправлены';

  @override
  String get docRequestsFilterAll => 'Все';

  @override
  String get docRequestsNew => 'Новый запрос';

  @override
  String get docRequestsPickClient => 'Выберите клиента';

  @override
  String get docRequestsNoClients =>
      'Клиентов пока нет. Запросите документ со страницы заказа';

  @override
  String get docRequestsClientUnavailable =>
      'Этому клиенту нельзя отправить запрос';

  @override
  String get docRequestsSellerEmpty =>
      'Здесь появятся документы, запрошенные у клиентов';

  @override
  String get docRequestsSellerEmptyTab => 'В этом разделе пока нет документов';

  @override
  String get docRequestsWaitingClient => 'Ждём, когда клиент отправит';

  @override
  String get docRequestsStepRequested => 'Запрошен';

  @override
  String get docRequestsStepSent => 'Отправлен';

  @override
  String get docRequestsStepWaiting => 'Ожидается';

  @override
  String docRequestsAskedAt(String date) {
    return 'Запрошен: $date';
  }

  @override
  String docRequestsStatusA11y(String status) {
    return 'Статус: $status';
  }

  @override
  String docRequestsFrom(String name) {
    return 'Запросил(а) $name';
  }

  @override
  String get docRequestsFromYourLawyer => 'Запросил ваш адвокат';

  @override
  String get docRequestsNote => 'Комментарий';

  @override
  String get docRequestsClosed => 'Закрыт';

  @override
  String get docRequestsMenu => 'Запрошенные документы';

  @override
  String get docRequestsToSend => 'Нужно отправить';

  @override
  String get docRequestsSentSection => 'Отправленные';

  @override
  String get docRequestsClosedSection => 'Закрытые';

  @override
  String get docRequestsEmptyTitle => 'Запрошенных документов нет';

  @override
  String get docRequestsEmptyText =>
      'Если адвокат или юрист запросит документ, он появится здесь.';

  @override
  String get docRequestsUnavailable =>
      'Эта функция пока недоступна. Попробуйте позже.';

  @override
  String get docRequestsUpload => 'Загрузить документ';

  @override
  String get docRequestsHow => 'Как отправить?';

  @override
  String get docRequestsSourceScan => 'Сканировать';

  @override
  String get docRequestsSourceScanHint =>
      'Края выравниваются сами, получится PDF';

  @override
  String get docRequestsSourceGallery => 'Фото из галереи';

  @override
  String get docRequestsSourceGalleryHint => 'Готовое фото документа';

  @override
  String get docRequestsSourceFiles => 'Выбрать файл';

  @override
  String docRequestsSourceFilesHint(int mb) {
    return 'PDF, Word или фото, до $mb МБ';
  }

  @override
  String get docRequestsPreview => 'Просмотреть';

  @override
  String get docRequestsPickAnother => 'Выбрать другой';

  @override
  String get docRequestsSendFile => 'Отправить';

  @override
  String get docRequestsSendCheck =>
      'Проверьте файл перед отправкой. Отправленный файл нельзя отозвать.';

  @override
  String docRequestsUploading(int percent) {
    return 'Загружено $percent%';
  }

  @override
  String get docRequestsUploaded => 'Документ отправлен';

  @override
  String get docRequestsUploadedLead =>
      'Запросивший специалист увидит его в приложении.';

  @override
  String get docRequestsView => 'Открыть';

  @override
  String get docRequestsPhoto => 'Фото';

  @override
  String get docRequestsAttentionOne => 'У вас запросили документ';

  @override
  String docRequestsAttentionMany(int count) {
    return 'У вас запросили документы: $count';
  }

  @override
  String docRequestsAttentionOneFrom(String name) {
    return '$name запросил(а) у вас документ';
  }

  @override
  String docRequestsAttentionManyFrom(String name, int count) {
    return '$name запросил(а) у вас документы: $count';
  }

  @override
  String get docRequestsOpenList => 'Посмотреть все';

  @override
  String get docRequestsScanPending => 'Файл проходит проверку безопасности';

  @override
  String get docRequestsFileBlocked => 'Файл не прошёл проверку безопасности';

  @override
  String get docRequestsOpenFailed => 'Не удалось открыть файл';

  @override
  String get docRequestsErrSellerOnly =>
      'Запрашивать документы могут только подтверждённые адвокаты и юристы';

  @override
  String docRequestsErrTooMany(int sec) {
    return 'Слишком много попыток. Повторите через $sec с';
  }

  @override
  String get docRequestsErrGone => 'Запрос не найден. Возможно, его отменили';

  @override
  String get docRequestsErrAlreadySent =>
      'Документ по этому запросу уже отправлен';

  @override
  String get docRequestsErrQuota =>
      'У адвоката закончилось место для документов. Отправьте позже';

  @override
  String docRequestsErrTooBig(int mb) {
    return 'Файл должен быть не больше $mb МБ';
  }

  @override
  String get docRequestsErrType =>
      'Такой файл отправить нельзя. Выберите PDF, Word или фото';

  @override
  String get docRequestsErrBroken =>
      'Не удалось прочитать файл. Выберите другой';

  @override
  String get docRequestsErrEmpty => 'Файл пустой. Выберите другой';

  @override
  String get docRequestsErrNoScanner =>
      'На этом телефоне нет сканера. Выберите файл или фото';

  @override
  String get docRequestsErrScanner => 'Не удалось открыть сканер';

  @override
  String get docRequestsErrPicker => 'Не удалось выбрать файл';

  @override
  String get docViewerModePages => 'Лист';

  @override
  String docViewerModePagesAt(int page, int total) {
    return 'Лист · $page/$total';
  }

  @override
  String get docViewerModeReading => 'Чтение';

  @override
  String get docViewerModeLabel => 'Вид документа';

  @override
  String docViewerPageCounter(int page, int total) {
    return '$page / $total';
  }

  @override
  String docViewerPages(int count) {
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
  String docViewerPageOf(int page, int total) {
    return 'Страница $page из $total';
  }

  @override
  String get docViewerEmpty => 'В документе нет текста';

  @override
  String get docViewerPageError => 'Не удалось показать страницу';

  @override
  String get docViewerFileErrorTitle => 'Не удалось открыть файл';

  @override
  String get docViewerFileUnsupported =>
      'Файл такого типа нельзя показать в приложении.';

  @override
  String get docViewerFileEncrypted => 'Файл защищён паролем.';

  @override
  String get docViewerFileDamaged =>
      'Файл повреждён или загружен не полностью.';

  @override
  String get docViewerFileTooLarge =>
      'Документ слишком большой для просмотра в приложении.';

  @override
  String get docViewerFileShareHint =>
      'Чтобы открыть его в другом приложении, нажмите «Поделиться».';

  @override
  String get documentsTitle => 'Юридические документы';

  @override
  String get documentsMyDocuments => 'Мои юридические документы';

  @override
  String get documentsSearchHint => 'Поиск: заявление, договор…';

  @override
  String get documentsAllLanguages => 'Все языки';

  @override
  String documentsTemplatesCount(int n) {
    return 'Шаблонов: $n';
  }

  @override
  String get documentsCatCivil => 'Гражданские';

  @override
  String get documentsCatEconomic => 'Экономические';

  @override
  String get documentsCatAdministrative => 'Административные';

  @override
  String get documentsCatCriminal => 'Уголовные';

  @override
  String get documentsLangUzCyrl => 'Узбекский (кириллица)';

  @override
  String get documentsLangUzLatn => 'Узбекский (латиница)';

  @override
  String get documentsLangRu => 'Русский';

  @override
  String get documentsLangEn => 'Английский';

  @override
  String get documentsFreeView => 'Просмотр бесплатно';

  @override
  String get documentsDocxBadge => 'DOCX';

  @override
  String documentsNoMatch(String q) {
    return 'По запросу «$q» ничего не найдено';
  }

  @override
  String get documentsNoMatchText =>
      'Попробуйте другое слово или смените направление.';

  @override
  String get documentsEmptyCategory => 'В этом направлении пока нет шаблонов';

  @override
  String get documentsEmptyCategoryText =>
      'Выберите другое направление или ищите по всему каталогу.';

  @override
  String get documentsClearSearch => 'Очистить поиск';

  @override
  String get documentsLoadMoreFailed => 'Не удалось загрузить. Повторить';

  @override
  String get documentsTemplateMissing => 'Шаблон не найден';

  @override
  String get documentsTemplateMissingText =>
      'Этот документ удалён или сейчас недоступен. Выберите другой в каталоге.';

  @override
  String get documentsPreviewTitle => 'Образец документа';

  @override
  String get documentsPreviewError => 'Не удалось показать образец';

  @override
  String get documentsResumeTitle => 'По этому документу у вас есть работа';

  @override
  String get documentsResume => 'Продолжить';

  @override
  String get documentsHowTitle => 'Как подготовим документ?';

  @override
  String get documentsFill => 'Заполню сам';

  @override
  String documentsFillSub(int n) {
    return 'Конструктор задаст $n вопросов. Документ соберётся из ответов';
  }

  @override
  String get documentsFillSubNone =>
      'Заполните в конструкторе и получите готовый файл';

  @override
  String get documentsStarting => 'Открываем конструктор…';

  @override
  String get documentsLawyer => 'Подготовить с дежурным адвокатом';

  @override
  String get documentsLawyerSub =>
      'Выбирать адвоката не нужно. Запрос возьмёт первый свободный дежурный адвокат';

  @override
  String get documentsDownloadClean => 'Скачать чистый шаблон';

  @override
  String get documentsDownloading => 'Скачиваем…';

  @override
  String get documentsFreeNote =>
      'Просмотр образца бесплатный. Скачивание и ручное заполнение зависят от тарифа.';

  @override
  String get documentsPool =>
      'Запрос попадёт в очередь дежурных адвокатов. Первый взявший адвокат выполнит работу, и откроется чат.';

  @override
  String get documentsNeedHint =>
      'Например: нужен договор аренды на 1 год, оплата ежемесячно…';

  @override
  String get documentsNeedGuide =>
      'Укажите нужные для документа данные: ФИО, реквизиты, регион, орган.';

  @override
  String get documentsNeedRequired => 'Коротко опишите, что нужно.';

  @override
  String get documentsTypeLabel => 'Тип документа';

  @override
  String get documentsSending => 'Отправляем…';

  @override
  String get documentsStartError => 'Не удалось открыть конструктор';

  @override
  String get documentsDownloadError => 'Не удалось скачать файл';

  @override
  String get documentsTabManual => 'Заполнил сам';

  @override
  String get documentsTabAi => 'С помощью ИИ';

  @override
  String get documentsTabLawyer => 'С адвокатом';

  @override
  String get documentsEmpty => 'Пока нет документов';

  @override
  String get documentsEmptyText =>
      'Как только вы заполните документ или отправите запрос, они появятся здесь.';

  @override
  String get documentsBrowse => 'Выбрать документ';

  @override
  String get documentsDownload => 'Скачать';

  @override
  String get documentsChatOpen => 'Чат с адвокатом';

  @override
  String get documentsChatNotYet =>
      'Как только адвокат возьмёт работу, вы сможете переписываться здесь.';

  @override
  String get documentsChatLoadError =>
      'Не удалось открыть чат. Попробуйте ещё раз.';

  @override
  String get documentsNextFill => 'Проверьте данные и создайте документ';

  @override
  String get documentsNextLawyer =>
      'Когда адвокат подготовит документ, скачайте его на этой странице';

  @override
  String get documentsNextDownload => 'Скачайте готовый документ';

  @override
  String get documentsNextTrack => 'Следите за статусом запроса';

  @override
  String get documentsMeetingActive => 'Встреча идёт';

  @override
  String get documentsStepPay => 'Оплата';

  @override
  String get documentsStepReview => 'Проверка юристом';

  @override
  String get documentsStepReady => 'Готово';

  @override
  String get documentsReadyToast => 'Ваш документ готов. Его можно скачать.';

  @override
  String get documentsStatusQuestionnaire => 'Заполняются данные';

  @override
  String get documentsStatusReadyToGenerate => 'Готов к созданию';

  @override
  String get documentsStatusAwaitingPayment => 'Ожидается оплата';

  @override
  String get documentsStatusPaymentPending => 'Ожидается оплата';

  @override
  String get documentsStatusPendingPayment => 'Ожидается оплата';

  @override
  String get documentsStatusPaymentRequired => 'Ожидается оплата';

  @override
  String get documentsStatusPaymentCancelled => 'Оплата отменена';

  @override
  String get documentsStatusPaymentRejected => 'Оплата отменена';

  @override
  String get documentsStatusLawyerReviewRequested =>
      'Отправлено адвокату на проверку';

  @override
  String get documentsStatusOpenPool => 'Ожидает адвоката';

  @override
  String get documentsStatusClaimed => 'Адвокат взял в работу';

  @override
  String get documentsStatusLawyerReview => 'Адвокат рассматривает';

  @override
  String get documentsStatusPendingReview => 'Ожидает проверки';

  @override
  String get documentsStatusInReview => 'Готовится';

  @override
  String get documentsStatusReview => 'На рассмотрении';

  @override
  String get documentsStatusFileReady => 'Документ готов';

  @override
  String get documentsStatusRated => 'Оценено';

  @override
  String get documentsStatusClosed => 'Закрыто';

  @override
  String get documentsStatusRejected => 'Отклонено';

  @override
  String get documentsStatusCancelled => 'Отменено';

  @override
  String get documentsNoAccess => 'У вас нет доступа к этому запросу.';

  @override
  String get documentsNotFound => 'Запрос не найден.';

  @override
  String get documentsNoFields => 'Дополнительные данные не нужны.';

  @override
  String documentsFilledOf(int done, int total) {
    return 'Заполнено $done/$total';
  }

  @override
  String documentsMissingN(int n) {
    return 'Не заполнено обязательных полей: $n';
  }

  @override
  String get documentsAllFilled => 'Все поля заполнены';

  @override
  String get documentsMissingServer =>
      'Некоторые обязательные поля не заполнены.';

  @override
  String get documentsRequiredField => 'Обязательное поле';

  @override
  String documentsSectionN(int n) {
    return 'Раздел $n';
  }

  @override
  String get documentsGenerate => 'Сформировать документ';

  @override
  String get documentsSaving => 'Сохранение…';

  @override
  String get documentsAnswersFailed => 'Ответы не сохранены';

  @override
  String get documentsDocPreview => 'Предпросмотр документа';

  @override
  String get documentsDateHint => 'дд.мм.гггг';

  @override
  String get documentsSelectHint => 'Выберите';

  @override
  String get documentsFree => 'Бесплатно';

  @override
  String get documentsPayLead =>
      'Оплатите, чтобы сгенерировать и открыть документ.';

  @override
  String get documentsPay => 'Оплатить и создать';

  @override
  String get documentsProcessing => 'Обработка…';

  @override
  String get documentsCheckStatus => 'Проверить статус';

  @override
  String get documentsBackToAnswers => 'Изменить данные';

  @override
  String get documentsPayFailed => 'Оплата не началась';

  @override
  String get documentsPayOpen => 'Перейти к оплате';

  @override
  String get documentsPayUnavailable =>
      'Платёжная система сейчас не работает. Попробуйте чуть позже.';

  @override
  String get documentsGeneratingTitle => 'Документ формируется';

  @override
  String get documentsGeneratingSub =>
      'Документ откроется здесь, как только будет готов. Эту страницу можно закрыть.';

  @override
  String get documentsLawyerReviewSub =>
      'Дежурные адвокаты рассматривают ваш запрос. Как только кто-то возьмёт его в работу, мы сообщим.';

  @override
  String get documentsLawyerReviewStatus => 'Ожидается дежурный адвокат';

  @override
  String get documentsClaimedTitle => 'Адвокат взял запрос в работу';

  @override
  String get documentsClaimedSub =>
      'Адвокат готовит ваш документ. При необходимости он свяжется с вами. Готовый документ откроется здесь.';

  @override
  String get documentsPendingTitle => 'Платёж обрабатывается';

  @override
  String get documentsPendingSub =>
      'Ваш платёж проверяется. Документ откроется здесь, когда будет готов. Эту страницу можно закрыть.';

  @override
  String get documentsStillPending =>
      'Оплата ещё не подтверждена. Проверьте чуть позже.';

  @override
  String get documentsStatusFailed => 'Не удалось проверить статус';

  @override
  String get documentsConstructorContinue => 'Продолжить в конструкторе';

  @override
  String get documentsGateTitle => 'Ожидается оплата';

  @override
  String get documentsGateSub =>
      'Запрос ещё не отправлен адвокатам. После оплаты он уйдёт к ним автоматически.';

  @override
  String get documentsGateStatus => 'Ожидается оплата';

  @override
  String get documentsGateNoFacts => 'Сумма оплаты здесь пока не отображается.';

  @override
  String get documentsGatePayMissing =>
      'Данные об оплате не пришли. Напишите в поддержку.';

  @override
  String documentsGatePages(int n) {
    return 'Документ: $n стр.';
  }

  @override
  String documentsGateIncluded(int n) {
    return 'Без оплаты: $n стр.';
  }

  @override
  String documentsGateExtra(int n) {
    return 'Сверх того: $n стр.';
  }

  @override
  String get documentsGateRefreshHint =>
      'Мы сообщим, когда статус изменится. Можно и не ждать — проверьте статус сами.';

  @override
  String get documentsGatePooled =>
      'Оплата подтверждена. Запрос в очереди адвокатов';

  @override
  String get documentsGatePooledSub =>
      'Сообщим, как только дежурный адвокат возьмёт работу.';

  @override
  String get documentsCancelledTitle => 'Оплата отменена';

  @override
  String get documentsCancelledSub => 'Запрос не отправлен адвокатам.';

  @override
  String get documentsClosedTitle => 'Запрос закрыт';

  @override
  String get documentsClosedText =>
      'Этот запрос закрыт или отменён. При необходимости выберите документ в каталоге заново.';

  @override
  String get documentsReady => 'Ваш документ готов';

  @override
  String get documentsFileGeneric => 'Готовый документ';

  @override
  String get documentsOpenFile => 'Открыть';

  @override
  String get documentsKeptInCabinet =>
      'Документ сохраняется в кабинете. Повторное скачивание не расходует лимит.';

  @override
  String get documentsStartNew => 'Заполнить новый документ с другими данными';

  @override
  String get documentsStaleNotice =>
      'Возможно, этот документ был создан ранее без данных. Заполните его заново с помощью кнопки ниже.';

  @override
  String get documentsFileError =>
      'Не удалось получить файл. Повторите попытку.';

  @override
  String get documentsPayFirst =>
      'Чтобы получить документ, сначала завершите оплату.';

  @override
  String get documentsReviewOpen => 'Отправить на проверку адвокату';

  @override
  String get documentsReviewNeedLabel => 'Что нужно проверить?';

  @override
  String get documentsReviewNeedDefault =>
      'Проверьте, пожалуйста, мой документ из конструктора';

  @override
  String get documentsReviewSubmit => 'Отправить';

  @override
  String get documentsReviewSent =>
      'Документ отправлен на проверку. Его рассмотрят дежурные адвокаты.';

  @override
  String get documentsReviewFailed => 'Не отправлено на проверку адвокату';

  @override
  String get documentsLawyerPendingLead =>
      'По этому документу запрос дежурному адвокату уже отправлен. Пока работа не завершена, новый запрос отправить нельзя.';

  @override
  String get documentsMeetingStarted =>
      'Адвокат начал встречу. Примите звонок.';

  @override
  String get documentsMyDocumentsSub => 'Статус заявок и готовые файлы';

  @override
  String get documentsCatalogLanguage => 'Язык документа';

  @override
  String get documentsCatalogSearchShort => 'Поиск документа';

  @override
  String get documentsFlowCase => 'ДЕЛО';

  @override
  String get documentsFlowLawyer => 'Адвокат';

  @override
  String get documentsFlowAssigning => 'Назначается';

  @override
  String get documentsFlowStepAnswers => 'Ответы';

  @override
  String get documentsFlowStepRequest => 'Запрос';

  @override
  String get documentsFlowStepWork => 'В работе';

  @override
  String documentsFlowStepN(int n) {
    return 'Этап $n из 4';
  }

  @override
  String get documentsFlowContinue => 'Продолжить заполнение';

  @override
  String get documentsFlowPay => 'Перейти к оплате';

  @override
  String get documentsFlowGateShort => 'После оплаты уйдёт адвокатам';

  @override
  String get documentsFlowPendingShort =>
      'После подтверждения документ будет подготовлен';

  @override
  String get documentsFlowGeneratingShort =>
      'Откроется здесь, как только будет готов';

  @override
  String get documentsFlowLawyerWaitShort =>
      'Работу возьмёт первый свободный адвокат';

  @override
  String get documentsFlowClaimedShort => 'Адвокат готовит ваш документ';

  @override
  String get documentsFlowClosedShort =>
      'При необходимости выберите документ в каталоге заново';

  @override
  String get documentsFlowEmptyMode => 'Таких документов пока нет';

  @override
  String get documentsFlowEmptyModeText =>
      'Выберите другой тип или подготовьте новый документ из каталога.';

  @override
  String get documentsFlowFilterLabel => 'Способ подготовки';

  @override
  String documentsFlowReadyAt(String date) {
    return 'Готов · $date';
  }

  @override
  String get documentsRequestTitle => 'Документ';

  @override
  String documentsRequestCreatedAt(String date) {
    return 'Создан: $date';
  }

  @override
  String documentsRequestFilled(int percent) {
    return 'Заполнено на $percent%';
  }

  @override
  String documentsRequestLeft(int n) {
    return 'Осталось обязательных полей: $n';
  }

  @override
  String get documentsRequestPlanTitle => 'Для создания документа нужен тариф';

  @override
  String get documentsRequestPlanText =>
      'С тарифом «Личный адвокат» вы сами заполняете документ и получаете готовый файл.';

  @override
  String get documentsRequestPlanAction => 'Выбрать тариф';

  @override
  String get documentsRequestGateRow => 'Оплата проверки адвокатом';

  @override
  String get documentsDoneView => 'Посмотреть документ';

  @override
  String get documentsDateDay => 'День';

  @override
  String get documentsDateMonth => 'Месяц';

  @override
  String get documentsDateYear => 'Год';

  @override
  String get documentsDateMonths =>
      'Январь,Февраль,Март,Апрель,Май,Июнь,Июль,Август,Сентябрь,Октябрь,Ноябрь,Декабрь';

  @override
  String get documentsCategoriesTitle => 'Направления';

  @override
  String documentsQuestionsN(int n) {
    return 'Вопросов: $n';
  }

  @override
  String get documentsPreviewExpand => 'Показать полностью';

  @override
  String get documentsShare => 'Поделиться';

  @override
  String get documentsShareFailed => 'Не удалось открыть окно «Поделиться».';

  @override
  String get documentsReviewOpenSub => 'Дежурный адвокат проверит ваш документ';

  @override
  String get documentsViewerOpen => 'Посмотреть документ';

  @override
  String documentsViewerCaption(String pages) {
    return 'Полный образец · $pages · бесплатно';
  }

  @override
  String get documentsViewerCaptionShort => 'Полный образец · бесплатно';

  @override
  String get documentsViewerSample => 'Образец';

  @override
  String get documentsViewerStartFill => 'Начать заполнение';

  @override
  String get documentsTemplateRecommended => 'Рекомендуем';

  @override
  String get documentsTemplateCleanSub => 'Word (DOCX) · по тарифу';

  @override
  String get documentsTemplatePlanNeeded => 'Нужен тариф';

  @override
  String get documentsLawyerSend => 'Отправить';

  @override
  String get documentsLawyerNeedLabel => 'Что нужно';

  @override
  String get documentsLawyerAlreadySent =>
      'Запрос по этому документу уже отправлен. Следите за ним в разделе «Мои юридические документы».';

  @override
  String get documentsGatePlanAction => 'Выбрать тариф';

  @override
  String get documentsGatePlanTitle => 'Для подготовки документов нужен тариф';

  @override
  String get documentsGatePlanText =>
      'С тарифом «Личный адвокат» вы заполняете документы в конструкторе и получаете готовый файл. Просмотр документа бесплатный.';

  @override
  String get documentsGatePlanFillTitle =>
      'Чтобы заполнить документ самостоятельно, нужен тариф';

  @override
  String get documentsGatePlanFillText =>
      'С тарифом «Личный адвокат» вы сами заполняете документ в конструкторе и получаете готовый файл. Просмотр документа бесплатный.';

  @override
  String get documentsGatePlanLawyerTitle =>
      'Для подготовки с адвокатом нужен тариф';

  @override
  String get documentsGatePlanLawyerText =>
      'С тарифом «Личный адвокат» вы отправляете запрос дежурному адвокату, и он подготовит документ. Просмотр документа бесплатный.';

  @override
  String get documentsGatePlanCleanTitle => 'Чтобы скачать шаблон, нужен тариф';

  @override
  String get documentsGatePlanCleanText =>
      'С тарифом «Личный адвокат» вы скачиваете чистый шаблон Word и заполняете его сами. Просмотр документа бесплатный.';

  @override
  String get documentsGatePlanAnswersTitle =>
      'Чтобы сохранить ответы, нужен тариф';

  @override
  String get documentsGatePlanAnswersText =>
      'С тарифом «Личный адвокат» ваши ответы сохраняются и из них собирается документ.';

  @override
  String get documentsGatePlanPaymentTitle =>
      'Чтобы получить документ, нужен тариф';

  @override
  String get documentsGatePlanPaymentText =>
      'С тарифом «Личный адвокат» вы создаёте и скачиваете готовый документ.';

  @override
  String get documentsGatePlanFileTitle => 'Чтобы получить файл, нужен тариф';

  @override
  String get documentsGatePlanFileText =>
      'С тарифом «Личный адвокат» вы скачиваете файл готового документа.';

  @override
  String get documentsGatePlanLimitTitle => 'Лимит тарифа исчерпан';

  @override
  String get documentsGatePlanLimitText =>
      'Лимит документов по вашему тарифу исчерпан. Выберите тариф побольше или дождитесь обновления лимита.';

  @override
  String get homeTitle => 'Главная';

  @override
  String get homeAiSend => 'Получить ответ';

  @override
  String get homeAiOpen => 'Полный AI-чат';

  @override
  String get homeServicesTitle => 'Услуги';

  @override
  String get homeServicesSub =>
      'Услуги с заранее известной ценой и понятным результатом';

  @override
  String get homeAllDayHint => 'Круглосуточно, 24/7';

  @override
  String get homeSvcDocsTitle => 'Юридические документы';

  @override
  String get homeSvcDocsSub => 'Заявление, договор, иск';

  @override
  String get homeSvcLawyersTitle => 'Адвокаты и юристы';

  @override
  String get homeSvcLawyersSub => 'Услуги адвокатов и юристов с ценами';

  @override
  String get homeSvcAiTitle => 'Искусственный интеллект';

  @override
  String get homeSvcAiSub => 'Мгновенный ответ на ваш вопрос по закону';

  @override
  String get homeSvcTrafficTitle => 'Юридическая консультация по ДТП';

  @override
  String get homeSvcTrafficSub => 'ДТП, страховка и возмещение ущерба';

  @override
  String get homeSvcOrdersTitle => 'Мои заказы услуг';

  @override
  String get homeSvcPlansTitle => 'Тарифы';

  @override
  String get homeAreasTitle => 'Выберите сферу вашей проблемы или вопроса';

  @override
  String get homeAreasSub =>
      'К какой сфере относится ваша проблема? Выберите направление. Мы покажем подходящие услуги и специалистов.';

  @override
  String get homeAreasAll => 'Все направления';

  @override
  String get homeSearchHint => 'Найдите адвоката, юриста или услугу';

  @override
  String get homeRegion => 'Регион';

  @override
  String get homeSearch => 'Найти';

  @override
  String get homeWorksTitle => 'Дела в работе';

  @override
  String get homeWorksAll => 'Смотреть все';

  @override
  String homeWorksStep(int n) {
    return '$n/4';
  }

  @override
  String get homeWorksChat => 'Открыть чат';

  @override
  String get homeWorksEmpty => 'Пока нет дел в работе';

  @override
  String get homeWorksEmptyText =>
      'Когда вы закажете услугу, ваши дела появятся здесь.';

  @override
  String get homeWorksEmptyCta => 'Найти специалиста';

  @override
  String get homeWorksCase => 'ДЕЛО';

  @override
  String get homeWorksSpecialist => 'Специалист';

  @override
  String get homeWorksAssigning => 'Назначается';

  @override
  String get homeTrackRequest => 'Запрос';

  @override
  String get homeTrackPayment => 'Оплата';

  @override
  String get homeTrackWork => 'В работе';

  @override
  String get homeTrackDone => 'Готово';

  @override
  String get homeStageRequest => 'Запрос принят';

  @override
  String get homeStageMatching => 'Подбирается специалист';

  @override
  String get homeStagePayment => 'Начнётся после оплаты';

  @override
  String get homeStageWork => 'Специалист работает';

  @override
  String get homeStageDone => 'Результат готов';

  @override
  String get homeReferralTitle => 'Пригласите друга';

  @override
  String get homeReferralText =>
      'Бонус за каждого друга. Если 5 и более друзей оформят подписку — до 5% скидки на вашу подписку.';

  @override
  String homeReferralJoined(int n) {
    return 'Рефералы: присоединилось $n';
  }

  @override
  String get homeAreaLaborSub => 'Увольнение, зарплата';

  @override
  String get homeAreaFamilySub => 'Брак, алименты, опека';

  @override
  String get homeAreaPropertySub => 'Аренда, купля-продажа';

  @override
  String get homeAreaTrafficSub => 'Страховка, возмещение ущерба';

  @override
  String get homeAreaBusinessSub => 'Предприятие, договор, налоги';

  @override
  String get homeAreaInheritanceSub => 'Завещание, оформление наследства';

  @override
  String get homeAreaCriminalSub => 'Защита, следствие';

  @override
  String get homeAreaConsumerSub => 'Возврат товара, услуги';

  @override
  String get homeAreaCyberSub => 'Кража с карты, мошенники';

  @override
  String get homeAreaDebtSub => 'Расписка, невозврат долга';

  @override
  String get homeOrderStatusNew => 'Новый';

  @override
  String get homeOrderStatusWaitingInfo => 'Ожидаются сведения';

  @override
  String get homeOrderStatusWaitingDocs => 'Ожидаются документы';

  @override
  String get homeOrderStatusWaitingPayment => 'Ожидает оплаты';

  @override
  String get homeOrderStatusFullPaymentRequired => 'Ожидает полной оплаты';

  @override
  String get homeOrderStatusPending => 'Ждём ответа исполнителя';

  @override
  String get homeOrderStatusCancellationReview => 'Отмена на рассмотрении';

  @override
  String get homeOrderStatusSellerSelection => 'Подбор исполнителя';

  @override
  String get homeOrderStatusSentToSeller => 'Отправлен исполнителю';

  @override
  String get homeOrderStatusPaid => 'Оплачен';

  @override
  String get homeOrderStatusAccepted => 'Принят';

  @override
  String get homeOrderStatusStarted => 'Работа начата';

  @override
  String get homeOrderStatusInProgress => 'В работе';

  @override
  String get homeOrderStatusResultReady => 'Результат готов';

  @override
  String get homeOrderStatusQualityCheck => 'На проверке качества';

  @override
  String get homeOrderStatusDelivered => 'Передан';

  @override
  String get homeOrderStatusClientConfirmation => 'Ждёт вашего подтверждения';

  @override
  String get homeOrderStatusResolutionRequired => 'Ожидает решения';

  @override
  String get homeOrderStatusRefundPending => 'Идёт возврат';

  @override
  String get homeOrderStatusReassigned => 'Передан другому специалисту';

  @override
  String get homeCatBiznesOchishVaKompaniya => 'Открытие бизнеса и компании';

  @override
  String get homeCatBrendIntellektualMulkVaInternet =>
      'Бренд, интеллектуальная собственность и интернет';

  @override
  String get homeCatDavlatOrganlariBilanNizolar => 'Споры с госорганами';

  @override
  String get homeCatHujjatVaArizalar => 'Документы и заявления';

  @override
  String get homeCatIqtisodBiznesVaQardorilikaOidIshlar =>
      'Экономика, бизнес и задолженность';

  @override
  String get homeCatJinoyatIshlari => 'Уголовные дела';

  @override
  String get homeCatLegalDocAdministrative => 'Административные';

  @override
  String get homeCatLegalDocCriminal => 'Уголовные';

  @override
  String get homeCatMamuriyIshlar => 'Административные дела';

  @override
  String get homeCatMehnatQonunchiligi => 'Трудовое право';

  @override
  String get homeCatMeros => 'Наследство';

  @override
  String get homeCatOilaVaNikoh => 'Семья и брак';

  @override
  String get homeCatQarzPulVaUndirish => 'Долги, деньги и взыскание';

  @override
  String get homeCatShartnomalar => 'Договоры';

  @override
  String get homeCatSoliqVaBojxona => 'Налоги и таможня';

  @override
  String get homeCatSudVaNizolar => 'Суды и споры';

  @override
  String get homeCatTadbirkorlikVaBiznesHimoyasi =>
      'Защита предпринимателей и бизнеса';

  @override
  String get homeCatUyJoyVaKochmasMulk => 'Жильё и недвижимость';

  @override
  String get homeCatXorijVizaVaMigratsiya => 'Зарубежье, визы и миграция';

  @override
  String get homeCatZararVaIstemolchiHuquqlari => 'Ущерб и права потребителей';

  @override
  String get homeLegalBusiness => 'Бизнес и налоги';

  @override
  String get homeLegalConsumer => 'Права потребителей';

  @override
  String get homeLegalCyber => 'Кибератака';

  @override
  String get homeLegalDebt => 'Взыскание долга';

  @override
  String get homeLegalCriminal => 'Уголовные дела';

  @override
  String get homeLegalFamily => 'Семейное право';

  @override
  String get homeLegalInheritance => 'Наследство';

  @override
  String get homeLegalLabor => 'Трудовое право';

  @override
  String get homeLegalProperty => 'Недвижимость';

  @override
  String get homeLegalTraffic => 'ДТП';

  @override
  String get homeRegionAndijan => 'Андижан';

  @override
  String get homeRegionBukhara => 'Бухара';

  @override
  String get homeRegionFergana => 'Фергана';

  @override
  String get homeRegionJizzakh => 'Джизак';

  @override
  String get homeRegionKashkadarya => 'Кашкадарья';

  @override
  String get homeRegionKhorezm => 'Хорезм';

  @override
  String get homeRegionNamangan => 'Наманган';

  @override
  String get homeRegionNavoi => 'Навои';

  @override
  String get homeRegionSamarkand => 'Самарканд';

  @override
  String get homeRegionTashkent => 'город Ташкент';

  @override
  String get homeRegionKarakalpakstan => 'Республика Каракалпакстан';

  @override
  String get homeRegionSyrdarya => 'Сырдарья';

  @override
  String get homeRegionSurkhandarya => 'Сурхандарья';

  @override
  String get homeRegionTashkentRegion => 'Ташкентская область';

  @override
  String get homeRoleAdvokat => 'Адвокат';

  @override
  String get homeRoleOrganization => 'Адвокатское бюро';

  @override
  String get homeRoleYurist => 'Юрист';

  @override
  String get homeSpecAdministrative => 'Административные дела';

  @override
  String get homeSpecCivil => 'Гражданские дела';

  @override
  String get homeSpecCriminal => 'Уголовные дела';

  @override
  String get homeSpecEconomic => 'Экономические дела';

  @override
  String get homeSpecFamily => 'Семейные дела';

  @override
  String get homeSpecIp => 'Интеллектуальная собственность';

  @override
  String get homeSpecLabor => 'Трудовые споры';

  @override
  String get homeSpecMigration => 'Миграция и гражданство';

  @override
  String get homeSpecRealEstate => 'Недвижимость';

  @override
  String get homeSpecTax => 'Налоговые споры';

  @override
  String get homeQuickLawyers => 'Специалисты';

  @override
  String get homeQuickOrders => 'Заказы';

  @override
  String get homeAiHints =>
      'Опишите ситуацию простыми словами — Tezkor Himoya поймёт и подскажет путь к решению\nОпишите ситуацию простыми словами — Tezkor Himoya поймёт\nОпишите ситуацию простыми словами\nОпишите ситуацию…\nЧто случилось?';

  @override
  String get homeSeeAll => 'Все';

  @override
  String get homeBannersLabel => 'Баннеры';

  @override
  String get homeBannerLawyers => 'Найдите надёжных адвокатов и юристов';

  @override
  String get homeBannerAi => 'ИИ-помощник на основе законов';

  @override
  String get homeBannerDocs => 'Смотрите любые документы бесплатно';

  @override
  String get homeServiceUrgent => 'Дежурный адвокат';

  @override
  String get homeServiceDocs => 'Составить документ';

  @override
  String get homeServiceAll => 'Услуги';

  @override
  String get homeServicePlans => 'Тарифы личного адвоката';

  @override
  String get homeServiceSos => 'Срочная помощь';

  @override
  String get homeBadgeNew => 'новое';

  @override
  String get homeBadge247 => '24/7';

  @override
  String get homeTourTitle => 'Коротко расскажу вам об этом приложении';

  @override
  String get homeTourText =>
      'Задать вопрос, выбрать услугу или вызвать дежурного адвоката можно в пару касаний.';

  @override
  String get homeTourStart => 'Покажите';

  @override
  String get homeTourAiText =>
      'Напишите свою проблему или вопрос искусственному интеллекту Tezkor Himoya AI — он даст профессиональный ответ на основе законодательства Узбекистана, а при необходимости подберёт подходящий вид юридической услуги и специалиста (адвоката или юриста).';

  @override
  String get homeTourServicesText =>
      'Раздел «Услуги» — здесь вы легко найдёте около 200 стандартизированных юридических и адвокатских услуг под вашу проблему, качество которых контролирует компания «Tezkor Himoya», заранее узнаете цены, выберете и оплатите нужную.';

  @override
  String get homeTourTrafficText =>
      'Раздел «ДТП» — если вы попали в дорожно-транспортное происшествие, отсюда вы сразу свяжетесь с дежурным адвокатом: он объяснит, что делать на месте и какие документы нужно оформить, и защитит ваши права.';

  @override
  String get homeTourUrgentText =>
      'Раздел «Срочный дежурный адвокат» работает 24/7: в любое время вы получаете юридическую помощь дистанционно — можно поговорить с адвокатом по видео или аудио, написать в чат или получить второе мнение.';

  @override
  String get homeTourSosText =>
      'Раздел «Срочная помощь» (SOS) — если вас задержали, вызвали в полицию, проводят обыск или идёт суд, одной кнопкой вы связываетесь с дежурным адвокатом. Доступно с тарифом «Личный адвокат».';

  @override
  String get homeTourNext => 'Далее';

  @override
  String get homeTourDone => 'Понятно';

  @override
  String get homeTourLater => 'Посмотрю позже';

  @override
  String get langNameUz => 'O\'zbekcha';

  @override
  String get langNameUzLatn => 'Özbekça';

  @override
  String get langNameUzCyrl => 'Ўзбекча';

  @override
  String get langNameRu => 'Русский';

  @override
  String get langNameEn => 'English';

  @override
  String get langBadgeOld => 'старый';

  @override
  String get langBadgeNew => 'новый';

  @override
  String get langHintUz => 'Действующая латиница';

  @override
  String langHintUzLatn(String letters) {
    return 'Новая латиница: $letters';
  }

  @override
  String get langHintUzCyrl => 'Кириллица';

  @override
  String get launchQuickAi => 'Спросить AI';

  @override
  String get launchQuickAiSub => 'Опишите ситуацию';

  @override
  String get launchQuickSos => 'Срочная помощь';

  @override
  String get launchQuickSosSub => 'Дежурный адвокат 24/7';

  @override
  String get launchQuickOrders => 'Мои заявки';

  @override
  String get launchQuickChats => 'Сообщения';

  @override
  String get launchQuickRequests => 'Заказы';

  @override
  String get launchQuickCases => 'Мои дела';

  @override
  String get launchQuickProfile => 'Профиль';

  @override
  String get launchQuickOnboarding => 'Пройти проверку';

  @override
  String get lawyerAiHints =>
      'Напишите вопрос по делу или закону, TH AI поможет\nНапишите вопрос по делу или закону\nСпросите о деле или законе\nНапишите вопрос…';

  @override
  String get lawyerAiOpen => 'Открыть TH AI';

  @override
  String get lawyerAiStop => 'Остановить';

  @override
  String get lawyerAiTitle => 'TH AI';

  @override
  String get lawyerAiTagline => 'Помощник по делам и клиентам';

  @override
  String get lawyerAiThinking => 'Готовлю ответ…';

  @override
  String get lawyerAiElapsed => 'Прошло времени';

  @override
  String get lawyerAiNewChat => 'Новый чат';

  @override
  String get lawyerAiIntroTitle => 'С чего начнём сегодня?';

  @override
  String get lawyerAiIntroText =>
      'Готовлю анализ и черновики по делам, срокам и запросам клиентов.';

  @override
  String get lawyerAiSuggest => 'Готовые вопросы';

  @override
  String get lawyerAiPromptPrioritize => 'Расставьте приоритеты в моих делах';

  @override
  String get lawyerAiPromptDeadlines => 'Покажите ближайшие сроки';

  @override
  String get lawyerAiDisclaimer =>
      'Ответ TH AI не является окончательным юридическим решением';

  @override
  String get lawyerAiLimited => 'Ограниченный режим: ответ может быть упрощён.';

  @override
  String get lawyerAiPartial => 'Часть данных не загрузилась.';

  @override
  String get lawyerAiEmptyAnswer => 'TH AI не вернул текстовый ответ.';

  @override
  String lawyerAiOpenTo(String title) {
    return 'Открыть: $title';
  }

  @override
  String get lawyerAiBasedOn => 'Основано на:';

  @override
  String get lawyerAiDraft => 'Черновик';

  @override
  String get lawyerAiShowAll => 'Показать полностью';

  @override
  String get lawyerAiShowLess => 'Свернуть';

  @override
  String get lawyerAiNotSent => 'Ответ не получен';

  @override
  String get lawyerAiStopped =>
      'Запрос остановлен. Вопрос сохранён, его можно отправить снова.';

  @override
  String get lawyerAiErrTimeout =>
      'Ответ ждали слишком долго. Попробуйте ещё раз чуть позже.';

  @override
  String get lawyerAiErrRate =>
      'Слишком много запросов. Попробуйте чуть позже.';

  @override
  String get lawyerAiErrFailed =>
      'TH AI сейчас не смог ответить. Попробуйте чуть позже.';

  @override
  String get lawyerAiErrMode => 'TH AI пока не настроен. Напишите в поддержку.';

  @override
  String get lawyerAiErrOther =>
      'Не удалось выполнить запрос. Попробуйте снова.';

  @override
  String get lawyerAiWriteSupport => 'Написать в поддержку';

  @override
  String get lawyerAiQuotaTitle => 'Месячный лимит исчерпан';

  @override
  String lawyerAiQuotaText(int used, int limit) {
    return 'Лимит запросов TH AI исчерпан ($used / $limit). Чтобы продолжить, выберите тариф.';
  }

  @override
  String get lawyerAiQuotaTextShort =>
      'Лимит запросов TH AI исчерпан. Чтобы продолжить, выберите тариф.';

  @override
  String get lawyerAiChoosePlan => 'Выбрать тариф';

  @override
  String get lawyerAiUnavailableTitle => 'TH AI пока недоступен';

  @override
  String get lawyerAiUnavailableText =>
      'Этот помощник не включён для вашего аккаунта. Если есть вопросы, напишите в поддержку.';

  @override
  String get lawyerAiCtxOrder => 'Заказ';

  @override
  String get lawyerAiCtxCase => 'Дело';

  @override
  String get lawyerAiCtxDocument => 'Запрос документа';

  @override
  String get lawyerAiCtxChat => 'Чат с клиентом';

  @override
  String get lawyerAiCtxMeeting => 'Встреча';

  @override
  String get lawyerAiCtxChecklist => 'Чек-лист';

  @override
  String get lawyerAiCtxEditor => 'Редактор документа';

  @override
  String get lawyerAiCtxQueue => 'Очередь заказов';

  @override
  String lawyerAiCtxLabel(String type, String title) {
    return '$type · $title';
  }

  @override
  String get lawyerAiCtxDetached => 'Контекст убран, вопросы общие';

  @override
  String get lawyerAiDetach => 'Убрать контекст';

  @override
  String get lawyerAiAttach => 'Вернуть контекст';

  @override
  String get lawyerAiMenu => 'Ещё';

  @override
  String get lawyerAiPromptSummarizeRequest => 'Кратко изложите запрос клиента';

  @override
  String get lawyerAiPromptMissingFacts =>
      'Найдите недостающие факты и доказательства';

  @override
  String get lawyerAiPromptWorkPlan => 'Составьте план работы';

  @override
  String get lawyerAiPromptFactTimeline => 'Постройте хронологию фактов';

  @override
  String get lawyerAiPromptEvidenceMap => 'Сопоставьте факты и доказательства';

  @override
  String get lawyerAiPromptContradictions => 'Найдите противоречия и риски';

  @override
  String get lawyerAiPromptReviewDraft => 'Проверьте черновик документа';

  @override
  String get lawyerAiPromptClientReply => 'Подготовьте ответ клиенту';

  @override
  String get lawyerAiPromptMeetingAgenda => 'Подготовьте повестку встречи';

  @override
  String get lawyerAiPromptMeetingSummary => 'Подведите итоги встречи';

  @override
  String get lawyerAiPromptScopeReview =>
      'Проверьте объём и дополнительные работы';

  @override
  String get lawyerAiPromptCompletionCheck =>
      'Проверьте готовность к завершению';

  @override
  String get lawyerAiPromptHandoffPack => 'Подготовьте пакет для передачи дела';

  @override
  String get lawyerAiActionUntitled => 'Черновик AI';

  @override
  String get lawyerAiActionPreview => 'Предложение AI';

  @override
  String get lawyerAiActionTypeSaveDraft => 'Черновик';

  @override
  String get lawyerAiActionTypeSaveNote => 'Заметка';

  @override
  String get lawyerAiActionTypeSaveWorkPlan => 'План работы';

  @override
  String get lawyerAiActionTypeSaveTimeline => 'Хронология';

  @override
  String get lawyerAiActionTypeSaveEvidenceMap => 'Карта доказательств';

  @override
  String get lawyerAiActionTypeSaveMeetingSummary => 'Итоги встречи';

  @override
  String get lawyerAiActionTypeDraftClientReply => 'Черновик ответа клиенту';

  @override
  String get lawyerAiActionTypeDraftComplaint => 'Черновик жалобы';

  @override
  String get lawyerAiActionTypeDraftDocument => 'Черновик документа';

  @override
  String get lawyerAiActionTypeCreateHandoff => 'Пакет передачи';

  @override
  String lawyerAiActionRelated(String title) {
    return 'Связано: $title';
  }

  @override
  String get lawyerAiActionManual =>
      'AI не выполняет это действие. Сделайте это в соответствующем разделе.';

  @override
  String get lawyerAiActionSave => 'Сохранить как черновик';

  @override
  String get lawyerAiActionSaving => 'Сохраняем…';

  @override
  String get lawyerAiActionSaved => 'Черновик сохранён';

  @override
  String get lawyerAiActionViewDrafts => 'Открыть черновики';

  @override
  String get lawyerAiActionNotExecuted =>
      'Не выполнено. AI не может выполнить это действие. Сделайте это сами в соответствующем разделе.';

  @override
  String get lawyerAiActionConfirmRequired =>
      'Для сохранения нужно подтверждение.';

  @override
  String get lawyerAiActionConfirm => 'Подтвердить';

  @override
  String get lawyerAiActionConfirmTitle => 'Подтвердите сохранение черновика';

  @override
  String get lawyerAiActionConfirmText =>
      'Текст будет сохранён только как черновик. Ничего не будет отправлено, оплачено или выполнено.';

  @override
  String get lawyerAiActionError => 'Черновик не сохранён. Попробуйте ещё раз.';

  @override
  String get lawyerAiErrNotFound =>
      'Выбранное дело не найдено или нет доступа. Уберите контекст и попробуйте снова.';

  @override
  String get lawyerAiErrContent => 'Нет текста для сохранения.';

  @override
  String get lawyerAiAiMade => 'Подготовлено AI';

  @override
  String get lawyerAiRate => 'Оценить';

  @override
  String lawyerAiRated(int rating) {
    return 'Ваша оценка: $rating/5';
  }

  @override
  String get lawyerAiFeedbackTitle => 'Как вам ответ?';

  @override
  String get lawyerAiFeedbackLead =>
      'Ваша оценка помогает улучшать ответы TH AI.';

  @override
  String lawyerAiFeedbackStar(int n) {
    return '$n из 5';
  }

  @override
  String get lawyerAiFeedbackUseful => 'Ответ был полезен';

  @override
  String get lawyerAiFeedbackComment =>
      'Комментарий (необязательно, без личных данных)';

  @override
  String get lawyerAiFeedbackSend => 'Отправить';

  @override
  String get lawyerAiFeedbackSent => 'Спасибо! Отзыв отправлен.';

  @override
  String get lawyerAiFeedbackError => 'Оценка не отправлена. Попробуйте снова.';

  @override
  String get lawyerAiFeedbackPick => 'Выберите оценку';

  @override
  String get lawyerAiDrafts => 'Черновики';

  @override
  String lawyerAiDraftsFor(String title) {
    return 'Черновики: $title';
  }

  @override
  String get lawyerAiDraftsAll => 'Все ваши черновики AI';

  @override
  String get lawyerAiDraftsEmptyCtx => 'Для этого дела черновиков нет';

  @override
  String get lawyerAiDraftsEmpty => 'Черновиков пока нет';

  @override
  String get lawyerAiDraftsEmptyHint =>
      'Черновики, предложенные AI, можно сохранить в чате после подтверждения.';

  @override
  String get lawyerAiDraftsUntitled => 'Черновик без названия';

  @override
  String get lawyerAiDraftStatusDraft => 'Черновик';

  @override
  String get lawyerAiDraftStatusSaved => 'Сохранено';

  @override
  String get lawyerAiDraftStatusCompleted => 'Завершено';

  @override
  String get lawyerAiDraftStatusArchived => 'В архиве';

  @override
  String get lawyerAiDraftStatusDeleted => 'Удалено';

  @override
  String get lawyerAiShare => 'Поделиться';

  @override
  String get lawyerAiTextTitle => 'Анализ по тексту';

  @override
  String get lawyerAiTextCard =>
      'Вставьте материалы дела или текст документа. TH AI проанализирует их';

  @override
  String get lawyerAiTextLead =>
      'Вставьте обстоятельства дела, факты или текст документа и выберите вид анализа.';

  @override
  String get lawyerAiTextLabel => 'Материалы дела или вопрос';

  @override
  String lawyerAiTextMin(int n) {
    return 'Введите не менее $n символов';
  }

  @override
  String get lawyerAiTextTools => 'Вид анализа';

  @override
  String get lawyerAiTextAsk => 'Отправить как вопрос';

  @override
  String get lawyerAiTextRun => 'Запустить анализ';

  @override
  String get lawyerAiTextFree => 'Свободный вопрос';

  @override
  String get lawyerAiTextFreeNote => 'TH AI ответит на ваш текст как на вопрос';

  @override
  String get lawyerAiTextAnswer => 'Ответ';

  @override
  String get lawyerAiTextPrivacy =>
      'Конфиденциальность: номера телефонов, адреса email, ПИНФЛ и номера паспортов скрываются перед отправкой в AI.';

  @override
  String get lawyerAiToolSummarize => 'Краткое изложение';

  @override
  String get lawyerAiToolChronology => 'Хронология';

  @override
  String get lawyerAiToolCompare => 'Сравнение';

  @override
  String get lawyerAiToolContradictions => 'Противоречия';

  @override
  String get lawyerAiToolMissing => 'Недостающие документы';

  @override
  String get lawyerAiToolDeadlines => 'Сроки';

  @override
  String get lawyerAiToolQuestions => 'Список вопросов';

  @override
  String get lawyerAiToolDraft => 'Черновик ответа';

  @override
  String get lawyerAiPageTitle => 'Искусственный интеллект';

  @override
  String get lawyerAiPlans => 'Тарифы TH AI';

  @override
  String get lawyerAiRecentDrafts => 'Недавние черновики';

  @override
  String get lawyerAiSeeAll => 'Все';

  @override
  String lawyerAiTrialPill(int n) {
    return '$n дн.';
  }

  @override
  String get lawyerAiTrialPillToday => 'сегодня';

  @override
  String get lawyerAssistDisclaimer =>
      'Черновик ИИ, не юридическое заключение. Проверьте перед отправкой.';

  @override
  String get lawyerAssistToolsTitle => 'Инструменты адвоката';

  @override
  String get lawyerAssistReplyTitle => 'Ответ с ИИ';

  @override
  String get lawyerAssistReplyLead =>
      'Выберите цель. TH AI подготовит три варианта ответа, выбранный попадёт в поле ввода.';

  @override
  String get lawyerAssistIntent => 'Цель';

  @override
  String get lawyerAssistIntentAuto => 'По переписке';

  @override
  String get lawyerAssistIntentGreeting => 'Приветствие';

  @override
  String get lawyerAssistIntentFirstContact => 'Первый контакт';

  @override
  String get lawyerAssistIntentRequestDocuments => 'Запросить документы';

  @override
  String get lawyerAssistIntentFeeQuote => 'Сообщить стоимость';

  @override
  String get lawyerAssistIntentPaymentReminder => 'Напоминание об оплате';

  @override
  String get lawyerAssistIntentStatusUpdate => 'Статус дела';

  @override
  String get lawyerAssistIntentDeadlineReminder => 'Напоминание о сроке';

  @override
  String get lawyerAssistIntentFollowUp => 'Повторная связь';

  @override
  String get lawyerAssistIntentMeetingSchedule => 'Назначить встречу';

  @override
  String get lawyerAssistIntentDecline => 'Вежливый отказ';

  @override
  String get lawyerAssistIntentExplainLawBasics => 'Объяснить процесс';

  @override
  String get lawyerAssistIntentClosing => 'Завершение дела';

  @override
  String get lawyerAssistIntentConfidentiality => 'Конфиденциальность';

  @override
  String get lawyerAssistTone => 'Тон';

  @override
  String get lawyerAssistToneFormal => 'Официальный';

  @override
  String get lawyerAssistToneFriendly => 'Дружелюбный';

  @override
  String get lawyerAssistLanguage => 'Язык ответа';

  @override
  String get lawyerAssistLangUz => 'Узбекский';

  @override
  String get lawyerAssistLangRu => 'Русский';

  @override
  String get lawyerAssistLangEn => 'Английский';

  @override
  String get lawyerAssistLangAuto => 'Автоматически';

  @override
  String get lawyerAssistInstruction => 'Дополнительное указание';

  @override
  String get lawyerAssistInstructionHint =>
      'Например: предложите встречу в четверг';

  @override
  String get lawyerAssistGet => 'Получить варианты';

  @override
  String get lawyerAssistAgain => 'Другие варианты';

  @override
  String get lawyerAssistWorking => 'TH AI готовит ответ…';

  @override
  String lawyerAssistVariant(int n) {
    return 'Вариант $n';
  }

  @override
  String get lawyerAssistUseText => 'Вставить в поле ввода';

  @override
  String lawyerAssistFillIn(String names) {
    return 'Заполните: $names';
  }

  @override
  String get lawyerAssistRisk => 'Проверьте';

  @override
  String get lawyerAssistFromTemplate => 'Выбрать шаблон';

  @override
  String get lawyerAssistFromTemplateNote =>
      'Готовые тексты: приветствие, оплата, документы и другое';

  @override
  String lawyerAssistRateLimited(int minutes) {
    return 'Лимит запросов на час исчерпан. Попробуйте через $minutes мин.';
  }

  @override
  String get lawyerAssistPaused =>
      'TH AI временно отключён. Попробуйте чуть позже.';

  @override
  String get lawyerAssistTemplatesTitle => 'Шаблоны ответов';

  @override
  String get lawyerAssistTemplatesSearch => 'Название или текст шаблона';

  @override
  String get lawyerAssistTemplatesEmpty => 'Шаблоны не найдены';

  @override
  String get lawyerAssistTemplatesEmptyText =>
      'Попробуйте другой раздел или слово.';

  @override
  String get lawyerAssistTemplatesNew => 'Новый шаблон';

  @override
  String get lawyerAssistTemplatesMine => 'Мои шаблоны';

  @override
  String get lawyerAssistCatFirstContact => 'Первый контакт';

  @override
  String get lawyerAssistCatDocuments => 'Документы';

  @override
  String get lawyerAssistCatFeePayment => 'Стоимость и оплата';

  @override
  String get lawyerAssistCatReminders => 'Напоминания';

  @override
  String get lawyerAssistCatStatus => 'Статус дела';

  @override
  String get lawyerAssistCatClosing => 'Завершение';

  @override
  String get lawyerAssistCatDifficult => 'Сложные ситуации';

  @override
  String get lawyerAssistCatConfidentiality => 'Конфиденциальность';

  @override
  String get lawyerAssistCatCustom => 'Другое';

  @override
  String get lawyerAssistVarClientName => 'Имя клиента';

  @override
  String get lawyerAssistVarLawyerName => 'Имя адвоката';

  @override
  String get lawyerAssistVarOrderTitle => 'Название заказа';

  @override
  String get lawyerAssistVarCaseNumber => 'Номер дела';

  @override
  String get lawyerAssistVarDeadline => 'Срок';

  @override
  String get lawyerAssistVarHearingDate => 'Дата заседания';

  @override
  String get lawyerAssistVarAmount => 'Сумма';

  @override
  String get lawyerAssistVarDocumentList => 'Список документов';

  @override
  String get lawyerAssistVarMeetingTime => 'Время встречи';

  @override
  String get lawyerAssistVarMeetingPlace => 'Место встречи';

  @override
  String get lawyerAssistVarNextStep => 'Следующий шаг';

  @override
  String get lawyerAssistVarContactPhone => 'Контактный телефон';

  @override
  String get lawyerAssistTemplateValues => 'Значения';

  @override
  String get lawyerAssistTemplateValuesNote =>
      'Пустые поля заполнятся из данных клиента или заказа.';

  @override
  String get lawyerAssistTemplatePrepare => 'Подготовить текст';

  @override
  String get lawyerAssistTemplateReady => 'Готовый текст';

  @override
  String get lawyerAssistTemplateText => 'Текст шаблона';

  @override
  String get lawyerAssistTemplateEditTitle => 'Редактировать шаблон';

  @override
  String get lawyerAssistTemplateName => 'Название';

  @override
  String get lawyerAssistTemplateNameHint =>
      'Например: Напоминание о документах';

  @override
  String get lawyerAssistTemplateSection => 'Раздел';

  @override
  String get lawyerAssistTemplateLanguage => 'Язык';

  @override
  String get lawyerAssistTemplateBody => 'Текст';

  @override
  String get lawyerAssistTemplateBodyHint => 'Уважаемый клиент, …';

  @override
  String get lawyerAssistTemplateInsert => 'Вставить поле';

  @override
  String get lawyerAssistTemplateInsertNote =>
      'В текст добавится поле вроде «Имя клиента» — оно заполнится при подготовке.';

  @override
  String get lawyerAssistTemplateSaved => 'Шаблон сохранён';

  @override
  String get lawyerAssistTemplateDelete => 'Удалить шаблон';

  @override
  String get lawyerAssistTemplateDeleteText =>
      'Шаблон будет удалён из списка. Восстановить его нельзя.';

  @override
  String get lawyerAssistTemplateDeleted => 'Шаблон удалён';

  @override
  String get lawyerAssistTemplateErrName => 'Название — от 2 до 120 символов';

  @override
  String get lawyerAssistTemplateErrBody => 'Текст — от 5 до 2000 символов';

  @override
  String lawyerAssistTemplateErrVariable(String names) {
    return 'Неизвестное поле: $names. Добавляйте только поля из списка.';
  }

  @override
  String get lawyerAssistTemplateErrLimit =>
      'Шаблонов уже 200. Удалите ненужные.';

  @override
  String get lawyerAssistIntakeTitle => 'Вопросы клиенту';

  @override
  String get lawyerAssistIntakeLead =>
      'Опишите ситуацию. TH AI найдёт недостающие факты и по порядку подскажет вопросы клиенту.';

  @override
  String get lawyerAssistIntakeLeadContext =>
      'Учитываются переписка с клиентом и данные заказа. При желании опишите ситуацию подробнее.';

  @override
  String get lawyerAssistIntakeCase => 'Ситуация';

  @override
  String get lawyerAssistIntakeCaseHint => 'Что рассказал клиент? Кратко';

  @override
  String get lawyerAssistIntakeArea => 'Область';

  @override
  String get lawyerAssistIntakeAreaAuto => 'Определит TH AI';

  @override
  String get lawyerAssistIntakeStart => 'Получить вопросы';

  @override
  String get lawyerAssistIntakeCaseShort =>
      'Опишите ситуацию хотя бы одним предложением';

  @override
  String get lawyerAssistIntakeWorking => 'TH AI готовит вопросы…';

  @override
  String lawyerAssistIntakeProgress(int done, int total) {
    return 'Отвечено: $done из $total';
  }

  @override
  String lawyerAssistIntakeQuestion(int n) {
    return 'Вопрос $n';
  }

  @override
  String lawyerAssistIntakeWhy(String why) {
    return 'Зачем: $why';
  }

  @override
  String get lawyerAssistIntakeAnswer => 'Ответ клиента';

  @override
  String get lawyerAssistIntakeAnswerHint => 'Напишите ответ';

  @override
  String get lawyerAssistIntakeAnswerDocs => 'Какие документы есть?';

  @override
  String get lawyerAssistIntakeAnswerPick => 'Выберите';

  @override
  String get lawyerAssistIntakeAnswerDate => 'Выберите дату';

  @override
  String get lawyerAssistIntakeSaveAnswer => 'Сохранить ответ';

  @override
  String get lawyerAssistIntakeSkip => 'Следующий вопрос';

  @override
  String get lawyerAssistIntakeNoQuestions => 'Вопросы закончились';

  @override
  String get lawyerAssistIntakeNoQuestionsText =>
      'Подготовьте резюме или добавьте сведения о ситуации.';

  @override
  String get lawyerAssistIntakeFacts => 'Известные факты';

  @override
  String get lawyerAssistIntakeMissing => 'Недостающие факты';

  @override
  String get lawyerAssistIntakeFlags => 'Обратите внимание';

  @override
  String get lawyerAssistIntakeDocs => 'Какие документы запросить';

  @override
  String lawyerAssistIntakeSure(int percent) {
    return 'уверенность $percent%';
  }

  @override
  String get lawyerAssistIntakeSummary => 'Резюме';

  @override
  String get lawyerAssistIntakeSummaryWorking => 'Готовим резюме…';

  @override
  String get lawyerAssistIntakeSaveToFolder => 'Сохранить в папку клиента';

  @override
  String get lawyerAssistIntakeSaved => 'Сохранено в папку клиента';

  @override
  String get lawyerAssistIntakeRestart => 'Начать заново';

  @override
  String get lawyerAssistIntakeTileLead => 'Что спросить';

  @override
  String get lawyerAssistRecTileLead => 'Текст звонков и встреч';

  @override
  String get lawyerAssistOrderAction => 'Вопросы';

  @override
  String get lawyerAssistRecTitle => 'Расшифровки записей';

  @override
  String get lawyerAssistRecLead =>
      'Записи звонков и встреч превращаются в текст и хранятся в папке клиента.';

  @override
  String get lawyerAssistRecSearch => 'Поиск по тексту';

  @override
  String get lawyerAssistRecEmpty => 'Записей нет';

  @override
  String get lawyerAssistRecEmptyText =>
      'Загрузите аудио — текст появится здесь.';

  @override
  String get lawyerAssistRecSearchEmpty => 'Это слово не найдено в записях';

  @override
  String get lawyerAssistRecUpload => 'Загрузить запись';

  @override
  String get lawyerAssistRecFilterReady => 'Готово';

  @override
  String get lawyerAssistRecFilterWorking => 'В работе';

  @override
  String get lawyerAssistRecFilterFailed => 'Ошибка';

  @override
  String get lawyerAssistRecFilterOffered => 'Предложено';

  @override
  String get lawyerAssistRecStatusQueued => 'В очереди';

  @override
  String get lawyerAssistRecStatusProcessing => 'Преобразуется в текст';

  @override
  String get lawyerAssistRecStatusDone => 'Текст готов';

  @override
  String get lawyerAssistRecStatusFailed => 'Не удалось распознать';

  @override
  String get lawyerAssistRecStatusOffered => 'Преобразовать в текст?';

  @override
  String get lawyerAssistRecStatusConsent => 'Нужно согласие';

  @override
  String get lawyerAssistRecStatusAudioDeleted => 'Аудио удалено';

  @override
  String get lawyerAssistRecFromCall => 'Звонок';

  @override
  String get lawyerAssistRecFile => 'Аудиофайл';

  @override
  String get lawyerAssistRecPickFile => 'Выбрать файл';

  @override
  String get lawyerAssistRecClient => 'Клиент';

  @override
  String get lawyerAssistRecClientNone => 'Без клиента';

  @override
  String get lawyerAssistRecName => 'Заголовок';

  @override
  String get lawyerAssistRecNameHint => 'Например: Первая встреча';

  @override
  String get lawyerAssistRecLanguage => 'Язык разговора';

  @override
  String get lawyerAssistRecConsent =>
      'Получено согласие собеседника на запись';

  @override
  String get lawyerAssistRecConsentNote =>
      'Отметьте согласие — без него запись не будет преобразована в текст.';

  @override
  String lawyerAssistRecUploading(int percent) {
    return 'Загрузка… $percent%';
  }

  @override
  String get lawyerAssistRecUploaded =>
      'Запись загружена. Сообщим, когда текст будет готов.';

  @override
  String get lawyerAssistRecErrFile => 'Выберите аудиофайл';

  @override
  String get lawyerAssistRecErrTooLarge => 'Файл больше 100 МБ';

  @override
  String get lawyerAssistRecErrTooLong => 'Запись длиннее 180 минут';

  @override
  String get lawyerAssistRecErrNotAudio => 'Загружаются только аудио или видео';

  @override
  String get lawyerAssistRecAccept => 'Преобразовать в текст';

  @override
  String get lawyerAssistRecConsentGiven => 'Согласие получено';

  @override
  String get lawyerAssistRecConsentAsk =>
      'Подтвердите, что собеседник согласился на запись, — после этого она будет преобразована в текст.';

  @override
  String get lawyerAssistRecFailedText =>
      'Не удалось преобразовать в текст. Попробуйте ещё раз.';

  @override
  String get lawyerAssistRecWorkingText =>
      'Текст появится здесь, когда будет готов.';

  @override
  String get lawyerAssistRecOfferedText =>
      'Звонок записан с согласия обеих сторон. Преобразовать в текст?';

  @override
  String get lawyerAssistRecText => 'Текст';

  @override
  String get lawyerAssistRecTextEmpty => 'Текст пуст';

  @override
  String get lawyerAssistRecEditText => 'Редактировать текст';

  @override
  String get lawyerAssistRecTextSaved => 'Текст сохранён';

  @override
  String get lawyerAssistRecVersions => 'Версии';

  @override
  String lawyerAssistRecVersion(int n) {
    return 'Версия $n';
  }

  @override
  String get lawyerAssistRecVersionAuto => 'Автоматически';

  @override
  String get lawyerAssistRecVersionEdit => 'Вручную';

  @override
  String get lawyerAssistRecVersionImport => 'Из звонка';

  @override
  String get lawyerAssistRecConflictTitle => 'Текст изменён в другом месте';

  @override
  String get lawyerAssistRecConflictText =>
      'Пока вы редактировали, текст сохранили на другом устройстве.';

  @override
  String get lawyerAssistRecConflictReload => 'Показать новый';

  @override
  String get lawyerAssistRecConflictMine => 'Сохранить мой';

  @override
  String get lawyerAssistRecSummary => 'Резюме';

  @override
  String get lawyerAssistRecSummaryMake => 'Подготовить резюме';

  @override
  String get lawyerAssistRecSummaryAgain => 'Подготовить заново';

  @override
  String get lawyerAssistRecSummaryWorking => 'Готовим резюме…';

  @override
  String get lawyerAssistRecActions => 'Что сделать';

  @override
  String get lawyerAssistRecKeyFacts => 'Ключевые факты';

  @override
  String get lawyerAssistRecRename => 'Переименовать';

  @override
  String get lawyerAssistRecRetranscribe => 'Распознать заново';

  @override
  String get lawyerAssistRecDeleteAudio => 'Удалить только аудио';

  @override
  String get lawyerAssistRecDeleteAudioText =>
      'Аудио удалится, текст и резюме останутся.';

  @override
  String get lawyerAssistRecDeleteAll => 'Удалить запись';

  @override
  String get lawyerAssistRecDeleteAllText =>
      'Аудио, текст и резюме будут удалены. Восстановить нельзя.';

  @override
  String get lawyerAssistRecDeleted => 'Запись удалена';

  @override
  String get lawyerAssistRecAudioDeleted => 'Аудио удалено';

  @override
  String get lawyerAssistRecRetranscribing => 'Распознаётся заново';

  @override
  String get lawyerAssistRecErrBusy => 'Запись сейчас распознаётся';

  @override
  String get lawyerAssistRecErrNoAudio =>
      'Аудио удалено — распознать заново нельзя';

  @override
  String get lawyerAssistRecErrNoText => 'Сначала нужен готовый текст';

  @override
  String get lawyerAssistRecErrSummary =>
      'Сейчас не удалось подготовить резюме. Попробуйте чуть позже.';

  @override
  String lawyerAssistRecMinutes(int minutes) {
    return '$minutes мин';
  }

  @override
  String lawyerAssistRecChars(int count) {
    return '$count симв.';
  }

  @override
  String get lawyerProfileNew => 'Новый';

  @override
  String get lawyerProfileAreas => 'Направления';

  @override
  String get lawyerProfilePlace => 'Регион';

  @override
  String get lawyerProfileLanguages => 'Языки';

  @override
  String get lawyerProfileOrganization => 'Организация';

  @override
  String get lawyerProfileVerifiedText => 'Прошёл 4-этапную проверку';

  @override
  String lawyerProfileFactA11y(String label, String value) {
    return '$label: $value';
  }

  @override
  String lawyerProfileRatingA11y(String rating, String reviews) {
    return 'Рейтинг $rating, $reviews';
  }

  @override
  String get lawyerTemplatesTitle => 'Шаблоны документов';

  @override
  String get lawyerTemplatesLead =>
      'Готовые шаблоны: ищите, выбирайте направление и открывайте нужный файл.';

  @override
  String get lawyerTemplatesSearchHints =>
      'Название, например, заявление или договор\nВведите название документа\nПоиск';

  @override
  String get lawyerTemplatesSearchClear => 'Очистить поиск';

  @override
  String get lawyerTemplatesAreas => 'Направление';

  @override
  String lawyerTemplatesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count шаблона',
      many: '$count шаблонов',
      few: '$count шаблона',
      one: '$count шаблон',
    );
    return '$_temp0';
  }

  @override
  String get lawyerTemplatesCatCivil => 'Гражданские';

  @override
  String get lawyerTemplatesCatEconomic => 'Экономические';

  @override
  String get lawyerTemplatesCatAdministrative => 'Административные';

  @override
  String get lawyerTemplatesCatCriminal => 'Уголовные';

  @override
  String get lawyerTemplatesLangUzCyrl => 'Узбекский (кириллица)';

  @override
  String get lawyerTemplatesLangUzLatn => 'Узбекский (латиница)';

  @override
  String get lawyerTemplatesLangRu => 'Русский';

  @override
  String get lawyerTemplatesLangEn => 'Английский';

  @override
  String get lawyerTemplatesDocx => 'DOCX';

  @override
  String lawyerTemplatesMore(int count, int left) {
    return 'Ещё $count · осталось $left';
  }

  @override
  String get lawyerTemplatesMoreFailed => 'Не удалось загрузить продолжение';

  @override
  String get lawyerTemplatesEmpty => 'Шаблонов пока нет';

  @override
  String get lawyerTemplatesEmptyText =>
      'Доступные шаблоны документов появятся здесь.';

  @override
  String lawyerTemplatesNoMatch(String query) {
    return 'По запросу «$query» ничего не найдено';
  }

  @override
  String get lawyerTemplatesNoMatchText =>
      'Попробуйте другое слово или смените направление.';

  @override
  String get lawyerTemplatesOpenFailed => 'Не удалось открыть файл шаблона';

  @override
  String get lawyerTemplatesNoFile => 'У этого шаблона пока нет файла';

  @override
  String get lawyerTemplatesOpening => 'Открывается';

  @override
  String get lawyerTemplatesSubtitle => 'Шаблон';

  @override
  String get lawyerTemplatesShare => 'Поделиться';

  @override
  String get lawyerTemplatesShareFailed => 'Не удалось поделиться файлом';

  @override
  String get lawyerTemplatesPlanTitle => 'Шаблоны доступны по тарифу';

  @override
  String get lawyerTemplatesPlanText =>
      'Чтобы скачать и заполнить шаблон, выберите тариф.';

  @override
  String get lawyerTemplatesPlanAction => 'Посмотреть тарифы';

  @override
  String get lawyersTitle => 'Адвокаты и юристы';

  @override
  String get lawyersSearchHint => 'Найдите адвоката, юриста или услугу';

  @override
  String get lawyersSearchAiHint => 'Например: нужен адвокат по ДТП';

  @override
  String get lawyersSearchClear => 'Очистить';

  @override
  String get lawyersAiThinking => 'AI подбирает подходящих специалистов';

  @override
  String lawyersAiFound(int n) {
    return 'AI нашёл подходящих специалистов: $n';
  }

  @override
  String get lawyersAiNone =>
      'AI не нашёл подходящих специалистов по этому запросу';

  @override
  String get lawyersAiDisclaimer =>
      'Этот поиск только помогает подобрать адвоката или юриста и не является юридической консультацией.';

  @override
  String get lawyersAiSuggested => 'Подходящие услуги:';

  @override
  String lawyersAiMatch(int pct) {
    return 'Совпадение $pct%';
  }

  @override
  String get lawyersAiPick => 'Выбор AI';

  @override
  String get lawyersAiReasons => 'Почему подходит';

  @override
  String lawyersCount(int n) {
    return 'Специалистов: $n';
  }

  @override
  String get lawyersBuyAutoSeller =>
      'Tezkor Himoya подберёт подходящего специалиста';

  @override
  String get lawyersBuyAutoNote =>
      'Tezkor Himoya подберёт специалиста по услуге, факторам и скорости ответа. Итоговую цену определяет Tezkor Himoya; оплата берётся полностью, специалист выбирается после её подтверждения.';

  @override
  String get lawyersBuyChooseMyself => 'Выберу специалиста сам';

  @override
  String get lawyersAreaNoServices => 'В этом направлении пока нет услуг';

  @override
  String get lawyersAreaNoServicesText =>
      'Выберите другое направление или посмотрите всех специалистов.';

  @override
  String get lawyersEmpty => 'Подходящих специалистов нет';

  @override
  String get lawyersEmptyText => 'Измените или сбросьте фильтры.';

  @override
  String get lawyersEmptyTextAi =>
      'Попробуйте обычные фильтры или попросите помощи у оператора.';

  @override
  String get lawyersLoadMore => 'Показать ещё';

  @override
  String get lawyersFilters => 'Фильтры';

  @override
  String get lawyersFiltersReset => 'Сбросить фильтры';

  @override
  String lawyersFiltersShow(int n) {
    return 'Показать результаты: $n';
  }

  @override
  String get lawyersFilterRegion => 'Регион';

  @override
  String get lawyersFilterAllRegions => 'Все регионы';

  @override
  String get lawyersFilterSellerType => 'Тип специалиста';

  @override
  String get lawyersFilterAllSellerTypes => 'Адвокаты и юристы';

  @override
  String get lawyersFilterArea => 'Направление';

  @override
  String get lawyersFilterAllAreas => 'Все направления';

  @override
  String get lawyersFilterExperience => 'Опыт';

  @override
  String lawyersFilterExpN(int n) {
    return '$n+ лет';
  }

  @override
  String get lawyersFilterRating => 'Рейтинг';

  @override
  String get lawyersFilterPriceMax => 'Цена (до)';

  @override
  String get lawyersFilterAny => 'Любой';

  @override
  String get lawyersFilterLanguage => 'Языки';

  @override
  String get lawyersKindAll => 'Все';

  @override
  String get lawyersRoleAdvokat => 'Адвокат';

  @override
  String get lawyersRoleYurist => 'Юрист';

  @override
  String get lawyersRoleOrganization => 'Адвокатское бюро';

  @override
  String get lawyersCardPromoted => 'Топ';

  @override
  String lawyersCardPromotedService(String service) {
    return 'Топ · $service';
  }

  @override
  String get lawyersCardNewSeller => 'Пока без оценок';

  @override
  String lawyersCardReviews(int count) {
    return 'Оценок: $count';
  }

  @override
  String lawyersCardExperience(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Опыт $n года',
      many: 'Опыт $n лет',
      few: 'Опыт $n года',
      one: 'Опыт $n год',
    );
    return '$_temp0';
  }

  @override
  String get lawyersCardSuccess => 'успех';

  @override
  String lawyersCardServicesMore(int n) {
    return '+$n';
  }

  @override
  String lawyersCardPriceFrom(String price) {
    return 'от $price сум';
  }

  @override
  String get lawyersPriceAsk => 'Цена по договорённости';

  @override
  String get lawyersPriceCapped => 'Цена снижена до максимально допустимой';

  @override
  String get lawyersCardBusy => 'Сейчас занят';

  @override
  String get lawyersCardDetails => 'Подробнее';

  @override
  String get lawyersOnlineNow => 'Онлайн, сейчас в сети';

  @override
  String get lawyersVerifiedTitle => 'Специалист, проверенный Tezkor Himoya';

  @override
  String get lawyersVerifiedDescription =>
      'Этот знак означает, что специалист прошёл 4-этапную проверку Tezkor Himoya.';

  @override
  String get lawyersDetailNotFound => 'Специалист не найден';

  @override
  String get lawyersDetailNotFoundText =>
      'Профиль убран из маркетплейса или ссылка неверна.';

  @override
  String get lawyersDetailBack => 'Все специалисты';

  @override
  String get lawyersDetailNoBio => 'Специалист пока ничего о себе не написал.';

  @override
  String get lawyersDetailBuy => 'Купить';

  @override
  String get lawyersDetailBought => 'Уже куплено';

  @override
  String get lawyersOpenOrder => 'Открыть заказ';

  @override
  String get lawyersBlockedUnverified =>
      'Специалист ещё не проверен. Пока его услугу купить нельзя.';

  @override
  String get lawyersBlockedBusy => 'Специалист сейчас занят. Попробуйте позже.';

  @override
  String get lawyersBlockedOwn => 'Это ваш профиль.';

  @override
  String get lawyersBlockedSeller =>
      'Купить услугу может только клиентский аккаунт.';

  @override
  String get lawyersServicesTitle => 'Услуги';

  @override
  String get lawyersServicesLead =>
      'Выберите услугу. Цену назначил сам специалист.';

  @override
  String get lawyersServicesEmpty => 'Сейчас нет услуг в продаже.';

  @override
  String lawyersDeliveryDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'За $n дня',
      many: 'За $n дней',
      few: 'За $n дня',
      one: 'За $n день',
    );
    return '$_temp0';
  }

  @override
  String lawyersDeliveryHours(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'За $n часа',
      many: 'За $n часов',
      few: 'За $n часа',
      one: 'За $n час',
    );
    return '$_temp0';
  }

  @override
  String get lawyersReviewsTitle => 'Отзывы клиентов';

  @override
  String get lawyersReviewsEmpty => 'Отзывов пока нет';

  @override
  String get lawyersReviewsEmptyText => 'Отзывы появятся после первых заказов.';

  @override
  String get lawyersReviewAnonymous => 'Клиент';

  @override
  String get lawyersReviewSellerReply => 'Ответ специалиста';

  @override
  String get lawyersStatAdvocacy => 'Адвокатский стаж';

  @override
  String get lawyersStatPrior => 'Опыт до адвокатуры';

  @override
  String lawyersStatYears(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n года',
      many: '$n лет',
      few: '$n года',
      one: '$n год',
    );
    return '$_temp0';
  }

  @override
  String get lawyersStatRating => 'Рейтинг';

  @override
  String get lawyersStatReviews => 'Оценки';

  @override
  String get lawyersStatExperience => 'Опыт';

  @override
  String get lawyersStatCases => 'Ведённые дела';

  @override
  String get lawyersStatSuccess => 'Успешные дела';

  @override
  String get lawyersStatCompleted => 'Выполненные заказы';

  @override
  String get lawyersStatGathering => 'Статистика собирается';

  @override
  String get lawyersSafeTitle => 'Безопасная покупка';

  @override
  String get lawyersSafe1 =>
      'Если специалист не примет заказ, подберём другого или вернём деньги.';

  @override
  String get lawyersSafe2 =>
      'До оплаты специалист не видит ваш номер телефона.';

  @override
  String get lawyersSafe3 =>
      'Переписка хранится в приложении. Договорённости не потеряются.';

  @override
  String get lawyersPrivateChat => 'Приватный чат';

  @override
  String get lawyersPrivateChatHint => 'Платный приватный чат без заказа';

  @override
  String get lawyersPrivateChatOpen => 'Открыть чат';

  @override
  String get lawyersPrivateChatPreparing => 'Готовим защищённый чат…';

  @override
  String get lawyersPaymentPaid => 'Оплата подтверждена';

  @override
  String get lawyersPaymentMissing =>
      'Данные об оплате пришли не полностью. Проверьте статус или напишите в поддержку.';

  @override
  String get lawyersPaymentUnavailable =>
      'Платёжная система сейчас не работает. Попробуйте чуть позже.';

  @override
  String get lawyersPaymentRecheck => 'Проверить сейчас';

  @override
  String lawyersPaymentAmount(String amount) {
    return 'Сумма платежа: $amount';
  }

  @override
  String get lawyersAchievementsTitle => 'Профессиональные достижения';

  @override
  String get lawyersAchievementsVerified => 'Подтверждено Tezkor Himoya';

  @override
  String lawyersAchievementsVerifiedOn(String date) {
    return 'Подтверждено Tezkor Himoya · $date';
  }

  @override
  String get lawyersShowMore => 'Показать ещё';

  @override
  String get lawyersRatingTitle => 'Как считается рейтинг';

  @override
  String get lawyersRatingLead =>
      'Учитываются только оплаченные и завершённые услуги; каждый фактор — из 100 баллов.';

  @override
  String lawyersRatingReviews(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n оценок',
      few: '$n оценки',
      one: '$n оценка',
    );
    return '$_temp0';
  }

  @override
  String get lawyersRatingUnratedWhy => 'Недостаточно реальных оценок';

  @override
  String get lawyersRatingRanking => 'Балл для места в списке';

  @override
  String get lawyersRatingFactorClientReviews => 'Оценки клиентов';

  @override
  String get lawyersRatingFactorCompletion => 'Завершённые заказы';

  @override
  String get lawyersRatingFactorAcceptance => 'Доля принятых';

  @override
  String get lawyersRatingFactorResponse => 'Скорость ответа';

  @override
  String get lawyersRatingFactorExperience => 'Подтверждённый опыт';

  @override
  String get lawyersRatingFactorAchievements => 'Подтверждённые достижения';

  @override
  String get lawyersRatingFactorOther => 'Другой фактор';

  @override
  String get lawyersRatingCompleted => 'Завершённые заказы';

  @override
  String get lawyersRatingResponse => 'Среднее время ответа';

  @override
  String lawyersRatingMinutes(int n) {
    return '$n мин';
  }

  @override
  String lawyersRatingHours(String n) {
    return '$n ч';
  }

  @override
  String get lawyersRatingExperience => 'Подтверждённый опыт';

  @override
  String lawyersRatingYears(int n) {
    return '$n г.';
  }

  @override
  String get lawyersRatingNoExperience => 'Пока не подтверждён';

  @override
  String lawyersRatingCalculatedAt(String date) {
    return 'Рассчитан: $date';
  }

  @override
  String get lawyersBuyTitle => 'Покупка услуги';

  @override
  String get lawyersBuySeller => 'Специалист';

  @override
  String get lawyersBuyNote => 'Опишите вашу проблему и правовой вопрос';

  @override
  String get lawyersBuyNoteHint =>
      'Например: спор по договору аренды, арендодатель не возвращает залог';

  @override
  String get lawyersBuySpeed => 'Как быстро с вами связаться?';

  @override
  String get lawyersSpeedWithin15Min => 'В течение 15 минут';

  @override
  String get lawyersSpeedWithin1Hour => 'В течение часа';

  @override
  String get lawyersSpeedToday => 'Сегодня';

  @override
  String get lawyersSpeedTomorrow => 'Завтра';

  @override
  String get lawyersBuySpeedHint => 'Выберите';

  @override
  String get lawyersBuyChannel => 'Способ связи';

  @override
  String get lawyersBuyChannelHint =>
      'Обычно общение начинается в чате. Если хотите, адвокат вам позвонит.';

  @override
  String get lawyersChannelChat => 'Чат';

  @override
  String get lawyersChannelAudio => 'Аудиозвонок';

  @override
  String get lawyersChannelVideo => 'Видеозвонок';

  @override
  String get lawyersBuyProviderTitle => 'Способ оплаты';

  @override
  String get lawyersProviderTelegram => 'Telegram';

  @override
  String get lawyersProviderTelegramHint => 'Подтверждает оператор';

  @override
  String get lawyersProviderPayme => 'Payme';

  @override
  String get lawyersProviderClick => 'Click';

  @override
  String get lawyersProviderAtmos => 'ATMOS';

  @override
  String get lawyersProviderOnlineHint => 'Картой онлайн';

  @override
  String get lawyersBuyTotalFull => 'Оплата · 100%';

  @override
  String get lawyersBuyTotalNote =>
      'Цену определяет Tezkor Himoya. Оплата берётся полностью; специалист получает запрос только после подтверждения оплаты.';

  @override
  String get lawyersBuySubmit => 'Купить';

  @override
  String get lawyersBuyPricing => 'Считаем цену…';

  @override
  String lawyersBuyProviderOff(String provider) {
    return '$provider сейчас не работает.';
  }

  @override
  String get lawyersBuyProviderOffText =>
      'Деньги не списаны. Можно продолжить другим способом оплаты.';

  @override
  String get lawyersBuyProviderOffSupport =>
      'Деньги не списаны. Другого способа оплаты сейчас нет. Напишите в поддержку.';

  @override
  String lawyersBuyProviderUseFallback(String provider) {
    return 'Оплатить через $provider';
  }

  @override
  String get lawyersBuyActive =>
      'У вас уже есть активный запрос к этому специалисту по этой услуге.';

  @override
  String get lawyersBuyActiveOpen => 'Открыть текущий заказ';

  @override
  String get lawyersBuyStaleSeller =>
      'Специалист или услуга не найдены. Список обновлён.';

  @override
  String get lawyersBuyStaleService =>
      'Специалист больше не оказывает эту услугу. Услуги обновлены.';

  @override
  String get lawyersBuyPayTitle => 'Ожидаем оплату';

  @override
  String get lawyersBuyPayLeadClick =>
      'Стоимость услуги оплачивается полностью через Click. После подтверждения оплаты запрос будет отправлен специалисту.';

  @override
  String get lawyersBuyPayLeadAtmos =>
      'Стоимость услуги оплачивается полностью через ATMOS. После подтверждения оплаты запрос будет отправлен специалисту.';

  @override
  String get lawyersBuyPayLeadMissing =>
      'Заказ создан. Страница оплаты пока не готова.';

  @override
  String get lawyersBuyPayMissing =>
      'Данные об оплате не пришли. Откройте заказ или напишите в поддержку.';

  @override
  String get lawyersBuyPaidTitle => 'Оплата подтверждена';

  @override
  String get lawyersBuyAcceptTitle =>
      'Оплата подтверждена, заказ отправлен специалисту';

  @override
  String get lawyersBuyAcceptLead =>
      'Специалист примет запрос в течение 30 минут. После этого откроется защищённый чат.';

  @override
  String get lawyersBuyAcceptNote =>
      'Если специалист не ответит или откажется, мы найдём другого или вернём деньги. Платить повторно не нужно.';

  @override
  String get lawyersBuyAcceptWait => 'Ждём ответа специалиста';

  @override
  String lawyersBuyAcceptLeft(String time) {
    return 'Ответ специалиста: осталось $time';
  }

  @override
  String get lawyersBuySentTitle => 'Отправлено специалисту';

  @override
  String get lawyersBuyPending => 'Ожидается подтверждение оплаты';

  @override
  String get lawyersBuyResolveTitle => 'Продолжаем работу по заказу';

  @override
  String get lawyersBuyResolveLead =>
      'Выбранный специалист не смог принять заказ. Выберите, как продолжить, на странице заказа.';

  @override
  String get lawyersBuyCompletedTitle => 'Эта услуга завершена';

  @override
  String get lawyersBuyRejectedTitle => 'Запрос отменён';

  @override
  String get lawyersBuyRejectedLead =>
      'Оплата не подтверждена. Деньги не списаны.';

  @override
  String get lawyersBuyToOrders => 'К моим заявкам';

  @override
  String get lawyersOptionsTitle => 'Дополнительные опции';

  @override
  String get lawyersOptionsOptional =>
      'Необязательно. Можно ничего не выбирать';

  @override
  String lawyersOptionsPicked(int n) {
    return 'Выбрано: $n';
  }

  @override
  String lawyersOptionPercent(String n) {
    return '+$n%';
  }

  @override
  String get lawyersOptionsBase => 'Базовая цена';

  @override
  String get lawyersOptionsTotal => 'Итоговая цена';

  @override
  String get lawyersOptionsFailed => 'Не удалось загрузить опции.';

  @override
  String get lawyersOptionsRecalc => 'Пересчитать';

  @override
  String get lawyersOptionsOption => 'Дополнение';

  @override
  String get lawyersErrOrderActive =>
      'По этой услуге у вас уже есть активный заказ.';

  @override
  String get lawyersErrUnknownPriceOptions =>
      'Одна из выбранных опций больше недоступна. Список опций обновлён.';

  @override
  String get lawyersErrDuplicatePriceOption =>
      'Одна опция выбрана дважды. Проверьте выбор.';

  @override
  String get lawyersErrNegativePriceAdjustment =>
      'Опция не может уменьшать цену. Список опций обновлён.';

  @override
  String get lawyersErrClientRequired => 'Чтобы заказать, войдите как клиент.';

  @override
  String get lawyersErrSellerUnavailable =>
      'Этот специалист сейчас не принимает заказы.';

  @override
  String get lawyersErrFullPaymentRequired =>
      'Сначала заказ нужно оплатить полностью.';

  @override
  String get lawyersErrProviderInvalid =>
      'Этот способ оплаты не поддерживается.';

  @override
  String get lawyersErrCurrencyNotSupported =>
      'Пока оплата возможна только в сумах.';

  @override
  String get lawyersErrProviderNotConfigured =>
      'Этот способ оплаты ещё не подключён.';

  @override
  String get lawyersErrProviderUnavailable =>
      'Платёжная система временно недоступна.';

  @override
  String get lawyersErrInvoiceRejected => 'Платёжная система не приняла счёт.';

  @override
  String get lawyersErrAttachmentsLimit => 'Прикреплено слишком много файлов.';

  @override
  String get lawyersErrChannelInvalid => 'Выберите способ связи заново.';

  @override
  String get lawyersErrSpeedInvalid => 'Выберите скорость связи заново.';

  @override
  String get lawyersLangUz => 'Узбекский';

  @override
  String get lawyersLangRu => 'Русский';

  @override
  String get lawyersLangEn => 'Английский';

  @override
  String get lawyersRegionTashkent => 'город Ташкент';

  @override
  String get lawyersRegionSamarkand => 'Самарканд';

  @override
  String get lawyersRegionFergana => 'Фергана';

  @override
  String get lawyersRegionBukhara => 'Бухара';

  @override
  String get lawyersRegionNamangan => 'Наманган';

  @override
  String get lawyersRegionAndijan => 'Андижан';

  @override
  String get lawyersRegionKashkadarya => 'Кашкадарья';

  @override
  String get lawyersRegionKhorezm => 'Хорезм';

  @override
  String get lawyersRegionJizzakh => 'Джизак';

  @override
  String get lawyersRegionNavoi => 'Навои';

  @override
  String get lawyersLegalLabor => 'Трудовое право';

  @override
  String get lawyersLegalFamily => 'Семейное право';

  @override
  String get lawyersLegalProperty => 'Недвижимость';

  @override
  String get lawyersLegalTraffic => 'ДТП';

  @override
  String get lawyersLegalBusiness => 'Бизнес и налоги';

  @override
  String get lawyersLegalInheritance => 'Наследство';

  @override
  String get lawyersLegalCriminal => 'Уголовные дела';

  @override
  String get lawyersLegalConsumer => 'Права потребителей';

  @override
  String get lawyersSpecCriminal => 'Уголовные дела';

  @override
  String get lawyersSpecEconomic => 'Экономические дела';

  @override
  String get lawyersSpecCivil => 'Гражданские дела';

  @override
  String get lawyersSpecFamily => 'Семейные дела';

  @override
  String get lawyersSpecLabor => 'Трудовые споры';

  @override
  String get lawyersSpecAdministrative => 'Административные дела';

  @override
  String get lawyersSpecTax => 'Налоговые споры';

  @override
  String get lawyersSpecIp => 'Интеллектуальная собственность';

  @override
  String get lawyersSpecMigration => 'Миграция и гражданство';

  @override
  String get lawyersSpecRealEstate => 'Недвижимость';

  @override
  String get lawyersCatOilaVaNikoh => 'Семья и брак';

  @override
  String get lawyersCatUyJoyVaKochmasMulk => 'Жильё и недвижимость';

  @override
  String get lawyersCatQarzPulVaUndirish => 'Долги, деньги и взыскание';

  @override
  String get lawyersCatSudVaNizolar => 'Суды и споры';

  @override
  String get lawyersCatJinoyatIshlari => 'Уголовные дела';

  @override
  String get lawyersCatMamuriyIshlar => 'Административные дела';

  @override
  String get lawyersCatMehnatQonunchiligi => 'Трудовое право';

  @override
  String get lawyersCatBiznesOchishVaKompaniya => 'Открытие бизнеса и компании';

  @override
  String get lawyersCatShartnomalar => 'Договоры';

  @override
  String get lawyersCatSoliqVaBojxona => 'Налоги и таможня';

  @override
  String get lawyersCatHujjatVaArizalar => 'Документы и заявления';

  @override
  String get lawyersCatDavlatOrganlariBilanNizolar => 'Споры с госорганами';

  @override
  String get lawyersCatMeros => 'Наследство';

  @override
  String get lawyersCatZararVaIstemolchiHuquqlari =>
      'Ущерб и права потребителей';

  @override
  String get lawyersCatTadbirkorlikVaBiznesHimoyasi =>
      'Защита предпринимателей и бизнеса';

  @override
  String get lawyersCatBrendIntellektualMulkVaInternet =>
      'Бренд, интеллектуальная собственность и интернет';

  @override
  String get lawyersCatXorijVizaVaMigratsiya => 'Зарубежье, визы и миграция';

  @override
  String get lawyersCatIqtisodBiznesVaQardorilikaOidIshlar =>
      'Экономика, бизнес и задолженность';

  @override
  String get lawyersCatLegalDocCriminal => 'Уголовные';

  @override
  String get lawyersCatLegalDocAdministrative => 'Административные';

  @override
  String get lawyersSearchShort =>
      'Проблема, услуга или имя\nУслуга или имя\nПоиск';

  @override
  String get lawyersOnlineShort => 'Онлайн';

  @override
  String get lawyersAboutTitle => 'О специалисте';

  @override
  String get lawyersDetailChooseService => 'Выбрать услугу';

  @override
  String get lawyersReadMore => 'Читать далее';

  @override
  String get lawyersReadLess => 'Свернуть';

  @override
  String get lawyersBuyStepNote => 'Опишите проблему';

  @override
  String get lawyersBuyStepContact => 'Связь';

  @override
  String get lawyersBuySummary => 'Детали оплаты';

  @override
  String get lawyersBuyStepPay => 'Оплата';

  @override
  String get lawyersBuyStepAccept => 'Принятие специалистом';

  @override
  String get lawyersBuyStepChat => 'Защищённый чат';

  @override
  String lawyersCardServicesCount(int n) {
    return 'Услуг: $n';
  }

  @override
  String get lawyersAllSpecialists => 'Все специалисты';

  @override
  String get lawyersCyberCategory => 'Киберпреступления';

  @override
  String get lawyersLangKaa => 'Каракалпакский';

  @override
  String get lawyersLangTr => 'Турецкий';

  @override
  String get lawyersLangAr => 'Арабский';

  @override
  String get lawyersRegionTashkentRegion => 'Ташкентская область';

  @override
  String get lawyersRegionKarakalpakstan => 'Республика Каракалпакстан';

  @override
  String get lawyersRegionSyrdarya => 'Сырдарья';

  @override
  String get lawyersRegionSurkhandarya => 'Сурхандарья';

  @override
  String get lawyersSpecialistsTitle => 'Специалисты';

  @override
  String get lawyersDutyLawyer => 'Срочный дежурный адвокат';

  @override
  String get lawyersDutyBadge => '24/7';

  @override
  String get lawyersCategoriesEmpty => 'Направлений пока нет';

  @override
  String get lawyersCategorySpecialists => 'Специалисты';

  @override
  String lawyersPriceThousands(int n) {
    return '$n тыс.';
  }

  @override
  String lawyersPriceMillions(int n) {
    return '$n млн';
  }

  @override
  String lawyersFilterPriceChip(String amount) {
    return 'до $amount';
  }

  @override
  String get lawyersServiceOrder => 'Оформить заказ';

  @override
  String get lawyersServicePriceTitle => 'Стоимость услуги';

  @override
  String get lawyersServiceTermTitle => 'Срок оказания услуги';

  @override
  String get lawyersServiceDocsTitle => 'Документы для получения услуги';

  @override
  String lawyersServiceDocsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n документов',
      few: '$n документа',
      one: '$n документ',
    );
    return '$_temp0';
  }

  @override
  String get lawyersServiceDocsNone => 'Не требуются';

  @override
  String get lawyersServiceAbout => 'Подробнее об услуге';

  @override
  String get lawyersServiceAboutTitle => 'Об услуге';

  @override
  String get lawyersServiceFormat => 'Формат';

  @override
  String get lawyersServiceFormatOnline => 'Онлайн';

  @override
  String get lawyersServiceFormatOffline => 'Офлайн (лично)';

  @override
  String get lawyersServiceFormatHybrid => 'Онлайн или офлайн';

  @override
  String get lawyersServiceExecutor => 'Исполнитель';

  @override
  String get lawyersServiceExecLawyer => 'Юрист';

  @override
  String get lawyersServiceExecAdvocate => 'Адвокат';

  @override
  String get lawyersServiceExecAny => 'Юрист или адвокат';

  @override
  String get lawyersServiceExecCallCenter => 'Дежурный юрист';

  @override
  String get lawyersServiceExecAi => 'TH AI';

  @override
  String get lawyersServiceExecConstructor => 'Вы сами, по готовому шаблону';

  @override
  String get lawyersServiceExecClient => 'Вы сами, по инструкции';

  @override
  String get lawyersServiceExecMulti => 'Несколько специалистов';

  @override
  String get lawyersServiceSellerNote => 'Комментарий специалиста';

  @override
  String get lawyersServiceAdvokatOnly => 'Только адвокат';

  @override
  String lawyersServiceDays(String value) {
    return 'За $value дн.';
  }

  @override
  String get lawyersServiceOptionsHint =>
      'Опции выбираются при оформлении заказа';

  @override
  String get lawyersServicePriceAskHint =>
      'Цена на эту услугу договорная. Купить её в приложении нельзя.';

  @override
  String get lawyersServiceBought =>
      'У вас уже есть открытый заказ по этой услуге';

  @override
  String get lawyersServiceGone => 'Эта услуга сейчас недоступна.';

  @override
  String get lawyersServiceReviewsTitle => 'Оценка и отзывы о специалисте';

  @override
  String get lawyersServiceOffersTitle => 'Специалисты по этой услуге';

  @override
  String get lawyersServiceShare => 'Поделиться';

  @override
  String lawyersServiceShareText(String service, String name) {
    return '$service — $name (Tezkor Himoya)';
  }

  @override
  String get lawyersServiceOtherSpecialists => 'Другие специалисты';

  @override
  String get lawyersServiceWrite => 'Написать специалисту';

  @override
  String get lawyersServicePriceAskChatHint =>
      'Цену вы согласуете со специалистом. Сначала напишите ему.';

  @override
  String get lawyersServiceAutoPriceHint =>
      'Цена зависит от специалиста. Выберите специалиста сами.';

  @override
  String get lawyersRatingLeadV4 =>
      'Каждый критерий оценивается из 5. Учитываются только оплаченные и завершённые услуги.';

  @override
  String lawyersRatingShare(String percent) {
    return 'доля $percent';
  }

  @override
  String lawyersRatingCompleteness(String percent) {
    return 'Заполнено на $percent';
  }

  @override
  String get lawyersRatingInitial => 'начальный балл';

  @override
  String lawyersRatingStarsA11y(String stars, String count) {
    return 'Оценки на $stars звёзд: $count';
  }

  @override
  String lawyersRatingCriterionA11y(String label, String score) {
    return '$label: $score из 5';
  }

  @override
  String get lawyersRatingFactorWorkQuality => 'Качество работы';

  @override
  String get lawyersRatingFactorDocuments => 'Документы';

  @override
  String get lawyersCatalogAutoPick => 'Специалиста подберёт Tezkor Himoya';

  @override
  String get legalTitle => 'Правовые документы';

  @override
  String get legalIndexSubtitle =>
      'Действующие документы, которые регулируют использование платформы Tezkor Himoya.';

  @override
  String legalVersion(String version) {
    return 'Версия $version';
  }

  @override
  String get legalEmpty => 'Пока нет опубликованных документов.';

  @override
  String get legalNotFound =>
      'Этот документ больше не действует или перемещён.';

  @override
  String get legalLoadError => 'Не удалось загрузить список документов.';

  @override
  String legalFallbackNote(String language) {
    return 'Документ показан на узбекском языке: перевод на $language язык ещё не опубликован.';
  }

  @override
  String get legalFallbackShort => 'На узбекском';

  @override
  String get legalLangRu => 'русский';

  @override
  String get legalLangEn => 'английский';

  @override
  String get legalDocTerms => 'Условия использования';

  @override
  String get legalDocPrivacy => 'Политика конфиденциальности';

  @override
  String get legalDocOffer => 'Пользовательское соглашение';

  @override
  String get legalDocCookie => 'Политика cookie';

  @override
  String get legalDocRemoteAssistance => 'Согласие на удалённую помощь';

  @override
  String get legalDocPaymentRefund => 'Правила оплаты, возврата и гарантий';

  @override
  String get legalDocRules => 'Правила платформы';

  @override
  String get legalDocPersonalData =>
      'Согласие на обработку персональных данных';

  @override
  String get legalTermsHint =>
      'Здесь собраны основные документы об использовании Tezkor Himoya. Нажмите на документ, чтобы прочитать его.';

  @override
  String legalTermsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count документа',
      many: '$count документов',
      few: '$count документа',
      one: '$count документ',
    );
    return '$_temp0';
  }

  @override
  String get legalGateTitle => 'Примите правовые документы';

  @override
  String get legalGateTitleUpdated => 'Правовые документы обновлены';

  @override
  String get legalGateText =>
      'Чтобы продолжить пользоваться Tezkor Himoya, ознакомьтесь с действующими версиями документов ниже и примите их.';

  @override
  String get legalGateAccept => 'Принять и продолжить';

  @override
  String get legalGateLogout => 'Выйти';

  @override
  String get legalGateSos => 'Нужна срочная помощь? SOS';

  @override
  String get legalGateEmpty =>
      'Список документов для принятия ещё не загружен.';

  @override
  String get legalGateAgree =>
      'Я ознакомлен(а) с документами выше и согласен(на) с ними';

  @override
  String get liveSttDictate => 'Голосовой ввод';

  @override
  String get liveSttLanguage => 'Язык голосового ввода';

  @override
  String get liveSttListening => 'Говорите…';

  @override
  String get liveSttFinishing => 'Превращаем речь в текст…';

  @override
  String get liveSttDone => 'Готово';

  @override
  String get liveSttCancel => 'Отмена';

  @override
  String get liveSttShort => 'Удерживайте кнопку и говорите';

  @override
  String get liveSttEmpty => 'Речь не услышана. Скажите ещё раз, чётче.';

  @override
  String get liveSttIncomplete =>
      'Часть речи не записалась. Проверьте и дополните текст.';

  @override
  String liveSttMaxDuration(int minutes) {
    return 'Прошло $minutes мин, запись остановлена. Нажмите ещё раз, чтобы продолжить.';
  }

  @override
  String get liveSttLost => 'Связь прервалась. Проверьте текст и продолжите.';

  @override
  String get liveSttBusy =>
      'Голосовой ввод сейчас занят. Попробуйте чуть позже.';

  @override
  String liveSttRateSeconds(int seconds) {
    return 'Слишком много попыток. Повторите через $seconds сек.';
  }

  @override
  String liveSttRateMinutes(int minutes) {
    return 'Слишком много попыток. Повторите через $minutes мин.';
  }

  @override
  String get liveSttDuplicate =>
      'Голосовой ввод открыт на другом устройстве. Сначала завершите его там.';

  @override
  String get liveSttInCall => 'Во время звонка надиктовать текст нельзя';

  @override
  String get liveSttMicBusy => 'Микрофон занят. Попробуйте чуть позже.';

  @override
  String get liveSttFailed =>
      'Не удалось превратить речь в текст. Попробуйте ещё раз.';

  @override
  String get liveSttSaveFailed =>
      'Не удалось сохранить язык. Попробуйте ещё раз.';

  @override
  String liveSttLanguageA11y(String name) {
    return 'Язык голосового ввода: $name';
  }

  @override
  String get liveSttMicDenied =>
      'Чтобы надиктовать текст, разрешите приложению Tezkor Himoya доступ к микрофону в настройках телефона.';

  @override
  String get meetingsTitle => 'Встречи';

  @override
  String get meetingsNew => 'Новая встреча';

  @override
  String get meetingsFilterActive => 'Идут';

  @override
  String get meetingsFilterScheduled => 'Запланированные';

  @override
  String get meetingsFilterPast => 'Прошедшие';

  @override
  String get meetingsHistory => 'История звонков';

  @override
  String get meetingsEmptyTitle => 'Встреч пока нет';

  @override
  String get meetingsEmptyText =>
      'Здесь появятся встречи, которые вы начали или на которые вас пригласили.';

  @override
  String get meetingsEmptyActive => 'Сейчас активных встреч нет.';

  @override
  String get meetingsEmptyScheduled => 'Запланированных встреч нет.';

  @override
  String get meetingsEmptyPast => 'Здесь появятся завершённые встречи.';

  @override
  String get meetingsUnavailableTitle => 'Не удалось открыть встречи';

  @override
  String get meetingsUnavailableText => 'Попробуйте ещё раз чуть позже.';

  @override
  String get meetingsClosed =>
      'Встречи откроются после проверки вашего аккаунта.';

  @override
  String get meetingsUntitled => 'Встреча без названия';

  @override
  String get meetingsHostedByYou => 'Вы организатор';

  @override
  String meetingsHostedBy(String name) {
    return 'Организатор: $name';
  }

  @override
  String meetingsParticipants(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n участника',
      many: '$n участников',
      few: '$n участника',
      one: '$n участник',
    );
    return '$_temp0';
  }

  @override
  String get meetingsJoin => 'Войти';

  @override
  String get meetingsRejoin => 'Вернуться';

  @override
  String get meetingsStateLive => 'Идёт';

  @override
  String meetingsSince(String time) {
    return 'с $time';
  }

  @override
  String meetingsOpensAt(String time) {
    return 'Откроется в $time';
  }

  @override
  String meetingsOpensOn(String date) {
    return 'Откроется $date';
  }

  @override
  String meetingsStartsInMin(int n) {
    return 'через $n мин';
  }

  @override
  String meetingsStartsInHour(int n) {
    return 'через $n ч';
  }

  @override
  String meetingsStartsInDay(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'через $n дня',
      many: 'через $n дней',
      few: 'через $n дня',
      one: 'через $n день',
    );
    return '$_temp0';
  }

  @override
  String get meetingsJoinClosed => 'Сейчас присоединиться нельзя';

  @override
  String get meetingsReady => 'Время начала наступило';

  @override
  String get meetingsEnded => 'Завершена';

  @override
  String meetingsEndedFor(String duration) {
    return 'Завершена · $duration';
  }

  @override
  String get meetingsCancelled => 'Отменена';

  @override
  String get meetingsExpired => 'Истекла';

  @override
  String get meetingsMissed => 'Пропущена';

  @override
  String get meetingsResumeTitle => 'Встреча ещё идёт. Вернуться?';

  @override
  String get meetingsResumeAction => 'Вернуться';

  @override
  String get meetingsJoinFailed =>
      'Не удалось подключиться к встрече. Попробуйте ещё раз.';

  @override
  String get meetingsVideo => 'Видео';

  @override
  String get meetingsAudio => 'Аудио';

  @override
  String get meetingsNewLead =>
      'Создайте видеовстречу с несколькими участниками и пригласите людей.';

  @override
  String get meetingsNameLabel => 'Название встречи';

  @override
  String get meetingsNameHint => 'напр., Консультация по делу';

  @override
  String meetingsNameAuto(String title) {
    return 'Если не указать: $title';
  }

  @override
  String get meetingsPeopleLabel => 'Участники';

  @override
  String get meetingsPeopleAdd => 'Добавить участника';

  @override
  String get meetingsPeopleMore => 'Добавить ещё';

  @override
  String get meetingsPeopleNeed => 'Выберите минимум 1 участника.';

  @override
  String meetingsPeopleRemove(String name) {
    return 'Убрать: $name';
  }

  @override
  String get meetingsSellerHint =>
      'Вы будете организатором. Ищите по имени или телефону среди своих клиентов, адвокатов и юристов.';

  @override
  String get meetingsOrderCallsHint =>
      'Звонок клиенту начинайте из чата оплаченного заказа.';

  @override
  String meetingsLimit(int n) {
    return 'Встреча длится до $n минут';
  }

  @override
  String get meetingsStart => 'Начать встречу';

  @override
  String meetingsDefaultTitle(String name) {
    return 'Видеовстреча с $name';
  }

  @override
  String meetingsDefaultTitleMore(String name, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Видеовстреча с $name и ещё $n участниками',
      many: 'Видеовстреча с $name и ещё $n участниками',
      few: 'Видеовстреча с $name и ещё $n участниками',
      one: 'Видеовстреча с $name и ещё $n участником',
    );
    return '$_temp0';
  }

  @override
  String get meetingsDefaultTitleNoName => 'Видеовстреча';

  @override
  String get meetingsPlanTitle => 'Для встреч нужен тариф';

  @override
  String get meetingsPlanText =>
      'Встречи не входят в ваш тариф или лимит исчерпан.';

  @override
  String get meetingsPlanAction => 'Выбрать тариф';

  @override
  String get meetingsNoPermission => 'Нет права открывать встречи.';

  @override
  String get meetingsBackendMissing => 'Эта возможность пока не включена.';

  @override
  String get meetingsStartFailed => 'Встреча не началась';

  @override
  String get meetingsPickTitle => 'Выберите участников';

  @override
  String get meetingsPickSearch => 'Имя, телефон или ID';

  @override
  String get meetingsPickHint => 'Введите имя, телефон или Tezkor Himoya ID.';

  @override
  String get meetingsPickEmpty => 'Никто не найден';

  @override
  String get meetingsPeopleSearchClosed =>
      'Поиск людей для вашего аккаунта закрыт.';

  @override
  String get meetingsPickDone => 'Готово';

  @override
  String meetingsPickDoneCount(int n) {
    return 'Готово · $n';
  }

  @override
  String get meetingsPickSelected => 'Выбран';

  @override
  String get meetingsRoleClient => 'Клиент';

  @override
  String get meetingsRoleAdvokat => 'Адвокат';

  @override
  String get meetingsRoleYurist => 'Юрист';

  @override
  String get meetingsRoleOperator => 'Оператор';

  @override
  String get meetingsLogOutgoing => 'Исходящий';

  @override
  String get meetingsLogAnswered => 'Принятый';

  @override
  String get meetingsLogDeclined => 'Отклонённый';

  @override
  String get meetingsLogMissed => 'Пропущенный';

  @override
  String get meetingsLogRinging => 'Идёт сейчас';

  @override
  String get meetingsLogToday => 'Сегодня';

  @override
  String get meetingsLogYesterday => 'Вчера';

  @override
  String get meetingsLogEmptyTitle => 'Звонков пока нет';

  @override
  String get meetingsLogEmptyText => 'Здесь появятся ваши звонки и встречи.';

  @override
  String get meetingsLogOpenChat => 'Открыть чат';

  @override
  String get meetingsJoining => 'Подключаемся к встрече…';

  @override
  String get meetingsJoinEndedTitle => 'Встреча завершена';

  @override
  String get meetingsJoinEndedText => 'Эта встреча уже завершена или отменена.';

  @override
  String get meetingsJoinNotFound => 'Встреча не найдена или недоступна вам.';

  @override
  String meetingsDurSec(int n) {
    return '$n сек';
  }

  @override
  String meetingsDurMin(int n) {
    return '$n мин';
  }

  @override
  String meetingsDurHour(int n) {
    return '$n ч';
  }

  @override
  String get navWorkspaceScanner => 'Сканер документов';

  @override
  String get newOrderArrivedTitle => 'Вам пришёл новый заказ';

  @override
  String get newOrderOfferTitle => 'Новый заказ для вас';

  @override
  String newOrderSoonTitle(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'На ответ осталось $minutes минут',
      few: 'На ответ осталось $minutes минуты',
      one: 'На ответ осталась $minutes минута',
    );
    return '$_temp0';
  }

  @override
  String get newOrderLater => 'Позже';

  @override
  String newOrderOthers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ещё $count новых заказов',
      few: 'Ещё $count новых заказа',
      one: 'Ещё $count новый заказ',
    );
    return '$_temp0';
  }

  @override
  String get newOrderGoneTitle => 'Ответ больше не нужен';

  @override
  String get newOrderGoneText => 'Заказ решён в другом месте';

  @override
  String get newOrderBannerTitle => 'Новый заказ';

  @override
  String get newOrderBannerOpen => 'Открыть';

  @override
  String get newOrderUrgentTitle => 'Вам назначен срочный запрос';

  @override
  String get newOrderUrgentText => 'Откройте и свяжитесь с клиентом';

  @override
  String get newOrderDocTitle => 'Новый запрос документа';

  @override
  String get newOrderDocText => 'Выполняет тот, кто возьмёт первым';

  @override
  String get newOrderLiveAccepted => 'Заказ принят';

  @override
  String get newOrderLiveDeclined => 'Заказ отклонён';

  @override
  String get newOrderLiveTaken => 'Заказ взял другой специалист';

  @override
  String get newOrderLiveReassigned => 'Заказ передан другому специалисту';

  @override
  String get newOrderRevokedText => 'Отвечать на этот заказ больше не нужно.';

  @override
  String get newOrderLiveCancelled => 'Заказ отменён';

  @override
  String get newOrderLiveClosed => 'Ответ больше не нужен';

  @override
  String newOrderLiveMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+$count заказов',
      few: '+$count заказа',
      one: '+$count заказ',
    );
    return '$_temp0';
  }

  @override
  String get newOrderLiveAnswer => 'Ответить';

  @override
  String get notificationsTitle => 'Уведомления';

  @override
  String get notificationsSettings => 'Настройки уведомлений';

  @override
  String get notificationsMarkAll => 'Отметить все';

  @override
  String get notificationsMarkShown => 'Показанные — прочитано';

  @override
  String get notificationsEmpty =>
      'Нет уведомлений.\nОбновления по вашим делам и платежам появятся здесь.';

  @override
  String get notificationsNoMatch =>
      'В этом разделе уведомлений нет.\nВыберите другой раздел.';

  @override
  String notificationsUnreadCount(int count) {
    return 'Непрочитанных: $count';
  }

  @override
  String get notificationsCatAll => 'Все';

  @override
  String get notificationsCatOrders => 'Заказы';

  @override
  String get notificationsCatPayments => 'Платежи';

  @override
  String get notificationsCatChat => 'Сообщения';

  @override
  String get notificationsCatDocuments => 'Документы';

  @override
  String get notificationsCatSystem => 'Tezkor Himoya';

  @override
  String get notificationsCatMarketing => 'Акции и скидки';

  @override
  String notificationsVia(String list) {
    return 'через $list';
  }

  @override
  String get notificationsChannelInApp => 'В приложении';

  @override
  String get notificationsChannelPush => 'Push';

  @override
  String get notificationsChannelTelegram => 'Telegram';

  @override
  String get notificationsChannelEmail => 'Email';

  @override
  String get notificationsChannelSms => 'SMS';

  @override
  String get notificationsChannelSecureChat => 'Защищённый чат';

  @override
  String get notificationsChannelMeetingInvite => 'Приглашение на встречу';

  @override
  String get notificationsDeliveryDelivered => 'Доставлено';

  @override
  String get notificationsDeliveryPending => 'Ожидает доставки';

  @override
  String get notificationsDeliveryFailed => 'Не доставлено';

  @override
  String get notificationsDeliveryUnknown => 'Статус неизвестен';

  @override
  String get notificationsChatBlocked => 'Сообщение отправлено на модерацию.';

  @override
  String get notificationsPrefsChannels => 'Каналы';

  @override
  String get notificationsPrefsChannelsLead => 'Куда присылать уведомления';

  @override
  String get notificationsPrefsTopics => 'Темы';

  @override
  String get notificationsPrefsTopicsLead => 'О чём сообщать';

  @override
  String get notificationsPrefPush => 'Push';

  @override
  String get notificationsPrefSms => 'SMS';

  @override
  String get notificationsPrefTelegram => 'Telegram';

  @override
  String get notificationsPrefEmail => 'Email';

  @override
  String get notificationsPrefOrders => 'Заказы';

  @override
  String get notificationsPrefPayments => 'Платежи';

  @override
  String get notificationsPrefMessages => 'Сообщения';

  @override
  String get notificationsPrefMarketing => 'Акции и скидки';

  @override
  String get notificationsPrefTelegramHint => 'Telegram не подключён';

  @override
  String get notificationsPrefSmsHint =>
      'SMS используется только как резервный канал для критичных событий.';

  @override
  String get notificationsPrefSaveFailed => 'Не удалось сохранить';

  @override
  String get notificationsEvMarketplacePurchaseRejectedTitle =>
      'Запрос на услугу отменён';

  @override
  String notificationsEvMarketplacePurchaseRejectedBody(String service) {
    return '«$service»: оплата не подтверждена, деньги не списаны.';
  }

  @override
  String get notificationsEvMarketplaceOrderPaidTitle =>
      'Новый заказ из маркетплейса';

  @override
  String notificationsEvMarketplaceOrderPaidBody(String body) {
    return 'Новый заказ с подтверждённой оплатой: $body';
  }

  @override
  String get notificationsEvMarketplacePurchaseApprovedTitle =>
      'Услуга активирована';

  @override
  String notificationsEvMarketplacePurchaseApprovedBody(String service) {
    return '«$service»: оплата подтверждена, чат открыт.';
  }

  @override
  String get notificationsEvMarketplacePurchaseRequestedTitle =>
      'Запрос на услугу отправлен';

  @override
  String notificationsEvMarketplacePurchaseRequestedBody(String service) {
    return '«$service»: ожидается подтверждение оплаты.';
  }

  @override
  String get notificationsEvOrderCreatedTitle => 'Заказ создан';

  @override
  String notificationsEvOrderCreatedBody(
    String service,
    String order,
    String status,
  ) {
    return 'Создан заказ $order по услуге «$service». Статус: $status.';
  }

  @override
  String get notificationsEvOrderAssignedTitle => 'Новый заказ';

  @override
  String notificationsEvOrderAssignedBody(String service, String order) {
    return 'Вам поступил новый заказ: «$service» ($order).';
  }

  @override
  String get notificationsEvOrderAcceptedTitle => 'Заказ принят';

  @override
  String notificationsEvOrderAcceptedBody(String order) {
    return 'Исполнитель принял ваш заказ $order.';
  }

  @override
  String get notificationsEvOrderDeclinedTitle => 'Заказ отклонён';

  @override
  String notificationsEvOrderDeclinedBody(String order) {
    return 'Исполнитель отклонил ваш заказ $order. Вы можете выбрать другого специалиста.';
  }

  @override
  String get notificationsEvOrderStatusChangedTitle => 'Статус заказа обновлён';

  @override
  String notificationsEvOrderStatusChangedBody(String order, String status) {
    return 'Статус заказа $order: $status.';
  }

  @override
  String get notificationsEvMilestonePaidTitle => 'Этап оплачен';

  @override
  String notificationsEvMilestonePaidBody(String milestone, String order) {
    return 'Получена оплата за этап «$milestone» ($order).';
  }

  @override
  String get notificationsEvMilestoneReleasedTitle => 'Оплата этапа выпущена';

  @override
  String notificationsEvMilestoneReleasedBody(String milestone, String order) {
    return 'Оплата за этап «$milestone» перечислена вам ($order).';
  }

  @override
  String get notificationsEvPaymentPaidTitle => 'Платёж получен';

  @override
  String notificationsEvPaymentPaidBody(String amount) {
    return 'Ваш платёж на $amount сум успешно принят.';
  }

  @override
  String get notificationsEvOrderPaymentUpdatedTitle =>
      'Оплата заказа обновлена';

  @override
  String notificationsEvOrderPaymentUpdatedBody(
    String order,
    String paymentStatus,
  ) {
    return 'Статус оплаты заказа $order: $paymentStatus.';
  }

  @override
  String get notificationsEvDocumentPaymentCreatedTitle =>
      'Создан платёж за документ';

  @override
  String notificationsEvDocumentPaymentCreatedBody(String doc, String amount) {
    return 'Ожидается оплата $amount сум за «$doc».';
  }

  @override
  String get notificationsEvDocumentRequestCreatedTitle =>
      'Запрос документа создан';

  @override
  String notificationsEvDocumentRequestCreatedBody(String doc, String status) {
    return 'Запрос «$doc» принят. Статус: $status.';
  }

  @override
  String get notificationsEvDocumentRequestFileReadyTitle => 'Документ готов';

  @override
  String notificationsEvDocumentRequestFileReadyBody(String doc) {
    return 'Документ «$doc» готов. Его можно скачать.';
  }

  @override
  String get notificationsEvContractSignatureOtpTitle => 'Код для подписания';

  @override
  String get notificationsEvContractSignatureOtpBody =>
      'Отправлен код подтверждения для подписания договора.';

  @override
  String get notificationsEvSecureChatMessageTitle => 'Новое сообщение';

  @override
  String get notificationsEvMeetingInviteTitle => 'Приглашение на видеовстречу';

  @override
  String notificationsEvMeetingInviteBody(String caller) {
    return '$caller приглашает вас на встречу.';
  }

  @override
  String get notificationsEvCallMissedTitle => 'Пропущенный звонок';

  @override
  String notificationsEvCallMissedBodyAudio(String caller) {
    return 'Аудиозвонок от $caller.';
  }

  @override
  String notificationsEvCallMissedBodyVideo(String caller) {
    return 'Видеозвонок от $caller.';
  }

  @override
  String get notificationsEvMeetingInProgressTitle => 'Встреча идёт';

  @override
  String get notificationsEvMeetingInProgressBody =>
      'Вы ещё не присоединились.';

  @override
  String get notificationsEvCalendarEventCreatedTitle =>
      'Событие добавлено в календарь';

  @override
  String notificationsEvCalendarEventCreatedBody(String eventTitle) {
    return '«$eventTitle» добавлено в ваш календарь.';
  }

  @override
  String get notificationsEvCalendarEventUpdatedTitle =>
      'Событие календаря обновлено';

  @override
  String notificationsEvCalendarEventUpdatedBody(
    String eventTitle,
    String status,
  ) {
    return '«$eventTitle» обновлено. Статус: $status.';
  }

  @override
  String get notificationsEvUrgentAdvokatGroupAssignedTitle =>
      'Вас выбрали для группового совещания';

  @override
  String get notificationsEvUrgentDirectionClassifiedTitle =>
      'Направление уточнено';

  @override
  String get notificationsEvSosRequestTitle => 'SOS-запрос';

  @override
  String notificationsEvSosRequestBody(String sos) {
    return 'Новый SOS-запрос: $sos.';
  }

  @override
  String get notificationsEvUpsellRedeemedTitle => 'Предложение куплено';

  @override
  String notificationsEvUpsellRedeemedBody(String offer) {
    return 'Клиент приобрёл ваше предложение «$offer».';
  }

  @override
  String get notificationsEvSellerRegisterApprovedTitle => 'Заявка одобрена';

  @override
  String get notificationsEvSellerRegisterApprovedBody =>
      'Ваш профиль подтверждён администратором. Теперь доступны все возможности кабинета.';

  @override
  String get notificationsEvSellerRegisterRejectedTitle => 'Заявка отклонена';

  @override
  String notificationsEvSellerRegisterRejectedBody(String reason) {
    return 'Ваша заявка отклонена. Причина: $reason';
  }

  @override
  String get notificationsOrderStatusNew => 'Новый';

  @override
  String get notificationsOrderStatusWaitingInfo => 'Ожидаются сведения';

  @override
  String get notificationsOrderStatusWaitingDocs => 'Ожидаются документы';

  @override
  String get notificationsOrderStatusWaitingPayment => 'Ожидает оплаты';

  @override
  String get notificationsOrderStatusPendingPayment => 'Ожидает оплаты';

  @override
  String get notificationsOrderStatusPaymentPending => 'Ожидает оплаты';

  @override
  String get notificationsOrderStatusFullPaymentRequired =>
      'Ожидает полной оплаты';

  @override
  String get notificationsOrderStatusPending => 'Ждём ответа исполнителя';

  @override
  String get notificationsOrderStatusCancellationReview =>
      'Отмена на рассмотрении';

  @override
  String get notificationsOrderStatusSellerSelection => 'Подбор исполнителя';

  @override
  String get notificationsOrderStatusSentToSeller => 'Отправлен исполнителю';

  @override
  String get notificationsOrderStatusPaid => 'Оплачен';

  @override
  String get notificationsOrderStatusAccepted => 'Принят';

  @override
  String get notificationsOrderStatusStarted => 'Работа начата';

  @override
  String get notificationsOrderStatusInProgress => 'В работе';

  @override
  String get notificationsOrderStatusResultReady => 'Результат готов';

  @override
  String get notificationsOrderStatusQualityCheck => 'На проверке качества';

  @override
  String get notificationsOrderStatusDelivered => 'Передан';

  @override
  String get notificationsOrderStatusClientConfirmation =>
      'Ждёт вашего подтверждения';

  @override
  String get notificationsOrderStatusCompleted => 'Завершён';

  @override
  String get notificationsOrderStatusRated => 'Оценён';

  @override
  String get notificationsOrderStatusLost => 'Не состоялся';

  @override
  String get notificationsOrderStatusCancelled => 'Отменён';

  @override
  String get notificationsOrderStatusDeclined => 'Отклонён';

  @override
  String get notificationsOrderStatusResolutionRequired => 'Ожидает решения';

  @override
  String get notificationsOrderStatusRefundPending => 'Идёт возврат';

  @override
  String get notificationsOrderStatusRefunded => 'Возвращён';

  @override
  String get notificationsOrderStatusReassigned =>
      'Передан другому специалисту';

  @override
  String get notificationsPayStatusPaid => 'Оплачено';

  @override
  String get notificationsPayStatusAdvancePaid => 'Внесён аванс';

  @override
  String get notificationsPayStatusPartialPaid => 'Оплачено частично';

  @override
  String get notificationsPayStatusPending => 'Ожидает оплаты';

  @override
  String get notificationsPayStatusUnpaid => 'Не оплачено';

  @override
  String get notificationsPayStatusRefunded => 'Возвращено';

  @override
  String get notificationsPayStatusFailed => 'Неуспешно';

  @override
  String get notificationsToday => 'Сегодня';

  @override
  String get notificationsYesterday => 'Вчера';

  @override
  String get notificationsEarlier => 'Ранее';

  @override
  String get notificationsTgConnect => 'Подключить';

  @override
  String get notificationsTgHintClient =>
      'Не подключён. Важные уведомления придут в Telegram, даже когда приложение закрыто.';

  @override
  String get notificationsTgHintSeller =>
      'Не подключён. О новых заказах и сроке ответа вы узнаете в Telegram, даже когда приложение закрыто.';

  @override
  String get notificationsTgLinkedBadge => 'Подключён';

  @override
  String get notificationsTgRelink => 'Привязать другой аккаунт Telegram';

  @override
  String get notificationsTgLinkTitle => 'Нажмите «Start» в боте';

  @override
  String get notificationsTgLinkText =>
      'Откройте ссылку и нажмите «Start» в боте Tezkor Himoya. Аккаунт привяжется автоматически.';

  @override
  String get notificationsTgRelinkHint =>
      'Нажмите «Start» в боте из другого аккаунта Telegram, затем нажмите «Готово».';

  @override
  String get notificationsTgOpen => 'Открыть в Telegram';

  @override
  String get notificationsTgCopy => 'Скопировать ссылку';

  @override
  String get notificationsTgCopied => 'Ссылка скопирована';

  @override
  String get notificationsTgOtherDevice =>
      'Если Telegram на другом устройстве, скопируйте ссылку и откройте её там.';

  @override
  String notificationsTgTimeLeft(String time) {
    return 'Ссылка действует ещё $time';
  }

  @override
  String get notificationsTgWaiting => 'Ждём подтверждения из Telegram';

  @override
  String get notificationsTgExpiredTitle => 'Срок действия ссылки истёк';

  @override
  String get notificationsTgExpiredText =>
      'Получите новую ссылку. Она действует 10 минут.';

  @override
  String get notificationsTgRegenerate => 'Получить новую ссылку';

  @override
  String get notificationsTgCancel => 'Отмена';

  @override
  String get notificationsTgDone => 'Готово';

  @override
  String get notificationsTgLinkedMsg => 'Аккаунт Telegram привязан';

  @override
  String get notificationsTgErrStart =>
      'Не удалось получить ссылку. Попробуйте снова.';

  @override
  String get notificationsTgErrUnavailable =>
      'Telegram-бот пока недоступен. Попробуйте позже.';

  @override
  String notificationsTgRetryIn(String time) {
    return 'Повторить можно через $time';
  }

  @override
  String get notificationsSearchHint => 'Поиск по уведомлениям';

  @override
  String get notificationsSearchClear => 'Очистить поиск';

  @override
  String get notificationsSearchEmptyTitle => 'Подходящих уведомлений нет';

  @override
  String get notificationsSearchEmptyText =>
      'Попробуйте другое слово или очистите поиск.';

  @override
  String get notificationsSearchLoadedOnly =>
      'Поиск идёт по загруженным уведомлениям. Чтобы найти старые, нажмите «Загрузить ещё» внизу.';

  @override
  String get notificationsTgOpenFailed =>
      'Не удалось открыть Telegram. Скопируйте ссылку и откройте её в Telegram.';

  @override
  String get notificationsTgConnectFull => 'Подключить Telegram';

  @override
  String get notificationsEvTranscriptionCallReadyTitle => 'Текст звонка готов';

  @override
  String get notificationsEvTranscriptionCallReadyBody =>
      'Запись звонка расшифрована.';

  @override
  String get notificationsEvTranscriptionFileReadyTitle => 'Текст файла готов';

  @override
  String get notificationsEvTranscriptionFileReadyBody => 'Файл расшифрован.';

  @override
  String get notificationsEvTranscriptionCallFailedTitle =>
      'Не удалось расшифровать звонок';

  @override
  String get notificationsEvTranscriptionFileFailedTitle =>
      'Не удалось расшифровать файл';

  @override
  String get notificationsEvTranscriptionFailedBody => 'Попробуйте ещё раз.';

  @override
  String get notificationsEvPaymentPaidBodyPlain =>
      'Ваш платёж успешно принят.';

  @override
  String get orderLiveHeadline => 'Заказ';

  @override
  String get orderLiveStepPaid => 'Оплата';

  @override
  String get orderLiveStepAccepted => 'Принят';

  @override
  String get orderLiveStepWork => 'В работе';

  @override
  String get orderLiveStepResult => 'Результат';

  @override
  String get orderLiveLeft => 'осталось';

  @override
  String get orderLiveAwaiting => 'Ждём ответа специалиста';

  @override
  String get orderLiveReassigning => 'Подбираем другого специалиста';

  @override
  String get orderLiveResolving => 'Этим занимается оператор Tezkor Himoya';

  @override
  String get orderLiveAccepted => 'Специалист принял заказ';

  @override
  String get orderLiveStarting => 'Работа скоро начнётся';

  @override
  String orderLiveStartingWith(String name) {
    return '$name · скоро начнёт работу';
  }

  @override
  String get orderLiveOpenChat => 'Открыть чат';

  @override
  String get orderLiveWorking => 'Специалист работает';

  @override
  String get orderLiveDueLeft => 'до сдачи';

  @override
  String get orderLivePaused => 'Ждём доплату';

  @override
  String get orderLiveChoose => 'Выберите, как продолжить';

  @override
  String get orderLiveChooseHint => 'Специалист не смог принять';

  @override
  String get orderLiveChooseOver => 'Время на выбор истекло';

  @override
  String get orderLiveChooseOverHint => 'Оператор свяжется с вами';

  @override
  String get orderLiveReview => 'Запрос на отмену рассматривается';

  @override
  String get orderLiveRate => 'Оцените работу';

  @override
  String get orderLiveRateAction => 'Оценить';

  @override
  String get orderLiveDone => 'Работа завершена';

  @override
  String get orderLiveCancelled => 'Заказ отменён';

  @override
  String get orderLiveRefund => 'Оплата будет возвращена';

  @override
  String orderLiveMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+$count заказов',
      few: '+$count заказа',
      one: '+$count заказ',
    );
    return '$_temp0';
  }

  @override
  String get orderMoneyPriceTitle => 'Состав цены';

  @override
  String get orderMoneyPartBase => 'Базовая цена услуги';

  @override
  String get orderMoneyPartOption => 'Выбранная опция';

  @override
  String get orderMoneyPartDiscount => 'Скидка';

  @override
  String get orderMoneyPartOther => 'Другая часть';

  @override
  String get orderMoneyBase => 'Базовая цена';

  @override
  String get orderMoneyOptions => 'Опции, выбранные клиентом';

  @override
  String get orderMoneyFactors => 'Факторы, задавшие предел цены';

  @override
  String get orderMoneyModRegion => 'Регион';

  @override
  String get orderMoneyModExperience => 'Опыт';

  @override
  String orderMoneyModExperienceRange(int min, int max) {
    return 'Опыт $min–$max лет';
  }

  @override
  String orderMoneyModExperienceFrom(int min) {
    return 'Опыт $min+ лет';
  }

  @override
  String orderMoneyModExperienceYears(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Опыт $n года',
      many: 'Опыт $n лет',
      few: 'Опыт $n года',
      one: 'Опыт $n год',
    );
    return '$_temp0';
  }

  @override
  String get orderMoneyModSellerPremium => 'Высокие результаты';

  @override
  String get orderMoneyModClientRating => 'Высокий рейтинг';

  @override
  String get orderMoneyModSector => 'Опыт в сфере';

  @override
  String get orderMoneyModReferral => 'Скидка по приглашению';

  @override
  String get orderMoneyModDiscount => 'Скидка';

  @override
  String get orderMoneyModOther => 'Дополнительный фактор';

  @override
  String get orderMoneyRange => 'Допустимый диапазон';

  @override
  String get orderMoneySelected => 'Цена, которую вы указали';

  @override
  String get orderMoneyFinal => 'Итоговая цена';

  @override
  String get orderMoneyCapped => 'Цена снижена до допустимого предела.';

  @override
  String get orderMoneyHistorical =>
      'Старый заказ. Цена записана по правилам того времени.';

  @override
  String get orderMoneyYours => 'Ваша часть';

  @override
  String get orderMoneyCommission => 'Комиссия Tezkor Himoya';

  @override
  String orderMoneyCommissionPct(String percent) {
    return 'Комиссия Tezkor Himoya · $percent%';
  }

  @override
  String get orderMoneyNet => 'Вы получите';

  @override
  String orderMoneyNetShort(String amount) {
    return 'вам $amount';
  }

  @override
  String get orderMoneyPayments => 'Платежи клиента';

  @override
  String get orderMoneyPayment => 'Платёж';

  @override
  String get orderMoneyPaySupplemental => 'Доплата';

  @override
  String get orderMoneyPayPaid => 'Оплачено';

  @override
  String get orderMoneyPayPending => 'Ожидается';

  @override
  String get orderMoneyPayFailed => 'Не прошёл';

  @override
  String get orderMoneyPayCancelled => 'Отменён';

  @override
  String get orderMoneyPayRefunded => 'Возвращён';

  @override
  String get orderMoneyPayPartlyRefunded => 'Частично возвращён';

  @override
  String get orderMoneyPayExpired => 'Истёк';

  @override
  String get orderMoneySettlement => 'Расчёт';

  @override
  String get orderMoneySettlePending => 'Ожидается';

  @override
  String get orderMoneySettleHeld => 'Удержано';

  @override
  String get orderMoneySettleComplaintHold => 'Удержано из-за жалобы';

  @override
  String get orderMoneySettleReworkHold => 'Удержано до завершения доработки';

  @override
  String get orderMoneySettleRefundRequired => 'Будет возвращено клиенту';

  @override
  String get orderMoneySettleReady => 'Готово к выплате';

  @override
  String get orderMoneySettleReleased => 'Готово к переводу';

  @override
  String get orderMoneySettleSettled => 'Переведено';

  @override
  String get orderMoneySettleRefunded => 'Возвращено клиенту';

  @override
  String get orderMoneyPayoutsTitle => 'Ваши выплаты';

  @override
  String get orderMoneyStageAccept => 'При принятии';

  @override
  String get orderMoneyStageChecklist => 'Первый этап';

  @override
  String get orderMoneyStageCompletion => 'Итоговая выплата';

  @override
  String get orderMoneyStageOther => 'Другой этап';

  @override
  String orderMoneyStagePct(String stage, String percent) {
    return '$stage · $percent%';
  }

  @override
  String get orderMoneyWhenAccept => 'За принятие заказа';

  @override
  String get orderMoneyWhenChecklist => 'Когда выполнены пункты первого этапа';

  @override
  String get orderMoneyWhenCompletion =>
      'После завершения и закрытия 15-минутного окна оценки';

  @override
  String get orderMoneyStatusDue => 'Будет выплачено';

  @override
  String get orderMoneyStatusProcessing => 'Переводится';

  @override
  String get orderMoneyStatusFailed => 'Сбой перевода, его решит оператор';

  @override
  String get orderMoneyStatusRecovery => 'Идёт возврат';

  @override
  String get orderMoneyStatusReview => 'На проверке';

  @override
  String get orderMoneyStatusHeld => 'Удержано';

  @override
  String get orderMoneyStatusPaid => 'Выплачено';

  @override
  String orderMoneyStatusPaidAt(String date) {
    return 'Выплачено · $date';
  }

  @override
  String get orderMoneyStatusOther => 'Ожидается';

  @override
  String get orderMoneyPlanned => 'Запланировано';

  @override
  String get orderMoneyPlanWaiting => 'Ожидает выполнения условия';

  @override
  String get orderMoneyPlanManual => 'Не запускается автоматически';

  @override
  String get orderMoneyPlanHeld => 'Удерживается';

  @override
  String get orderMoneyManualNote =>
      'В чек-листе этого заказа нет пунктов первого этапа. Поэтому выплата первого этапа не запускается автоматически.';

  @override
  String get orderMoneyNoPlan =>
      'В этом заказе план выплат не записан. Показаны только созданные выплаты.';

  @override
  String get orderMoneyHeldWindow =>
      'У клиента 15 минут на оценку или жалобу. Итоговая выплата поступит после этого.';

  @override
  String get orderMoneyHeldComplaint =>
      'Жалоба клиента на рассмотрении. Итоговая выплата удержана до решения.';

  @override
  String get orderMoneyHeldRework =>
      'Работа на доработке. Итоговая выплата удержана до её завершения.';

  @override
  String orderMoneyReleaseAfter(String date) {
    return 'Примерно после $date';
  }

  @override
  String get orderMoneyLoadError => 'Не удалось загрузить выплаты';

  @override
  String orderMoneyGroupFirst(String percent) {
    return 'Первый этап · $percent%';
  }

  @override
  String orderMoneyGroupFinal(String percent) {
    return 'Итоговый · $percent%';
  }

  @override
  String get orderMoneyGroupFirstLead =>
      'Когда каждый пункт выполнен или пропущен с причиной, выплата поступает на ваш баланс.';

  @override
  String get orderMoneyGroupFinalLead => 'Итоговые пункты перед сдачей работы.';

  @override
  String orderMoneyGroupSkipped(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n пропущено с причиной',
      many: '$n пропущено с причиной',
      few: '$n пропущено с причиной',
      one: '$n пропущен с причиной',
    );
    return '$_temp0';
  }

  @override
  String orderMoneyGroupTodo(int n, String share) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Выполните ещё $n пункта',
      many: 'Выполните ещё $n пунктов',
      few: 'Выполните ещё $n пункта',
      one: 'Выполните ещё $n пункт',
    );
    return '$_temp0, и $share сразу поступят на ваш баланс.';
  }

  @override
  String orderMoneyGroupFinalWhen(String share) {
    return '$share выплачиваются после завершения заказа и закрытия 15-минутного окна оценки клиента.';
  }

  @override
  String orderMoneyGroupUnstaged(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'У $n пункта',
      many: 'У $n пунктов',
      few: 'У $n пунктов',
      one: 'У $n пункта',
    );
    return '$_temp0 не указан этап выплаты. Они считаются в итоговой выплате.';
  }

  @override
  String get orderMoneyBadgeOpenFirst => 'В работе';

  @override
  String get orderMoneyBadgeOpenFinal => 'После завершения';

  @override
  String get orderMoneyBadgeRecording => 'Этап выполнен';

  @override
  String get orderMoneyBadgeSending => 'Переводится';

  @override
  String get orderMoneyBadgePaid => 'На вашем балансе';

  @override
  String get orderMoneyBadgeIssue => 'Задерживается';

  @override
  String get orderMoneyBadgeHeld => 'Удержано';

  @override
  String orderMoneyShare(String percent) {
    return '$percent%';
  }

  @override
  String orderMoneyShareWith(String percent, String amount) {
    return '$percent% ($amount)';
  }

  @override
  String orderMoneyCheerStageDone(String percent) {
    return 'Этап $percent% выполнен';
  }

  @override
  String get orderMoneyCheerFinalDone => 'Итоговый этап выполнен';

  @override
  String orderMoneyCheerSending(String share) {
    return '$share отправляются на ваш баланс';
  }

  @override
  String orderMoneyCheerPaid(String share) {
    return '$share зачислены на ваш баланс';
  }

  @override
  String get orderMoneyCheerFinalIssue => 'Итоговая выплата задерживается';

  @override
  String get orderMoneyCheerFinalHeld => 'Итоговая выплата удержана';

  @override
  String get orderMoneyCheerRecordingText =>
      'Выплата появится здесь, как только Tezkor Himoya её оформит.';

  @override
  String get orderMoneyCheerSendingText =>
      'Этап выполнен. Когда деньги поступят, здесь появится «На вашем балансе».';

  @override
  String get orderMoneyCheerPaidText =>
      'Отличная работа! Деньги уже на вашем балансе.';

  @override
  String get orderMoneyCheerIssueText =>
      'При переводе возникла проблема. Оператор Tezkor Himoya её решает.';

  @override
  String get orderMoneyCheerHeldText =>
      'Выплата пока удержана. Её статус обновится здесь.';

  @override
  String get orderMoneyCheerFinalSendingText =>
      'Заказ завершён, 15-минутное окно закрыто.';

  @override
  String get orderMoneyCheerFinalPaidText =>
      'Все выплаты по этому заказу завершены.';

  @override
  String get orderMoneyCheerFinalHeldText =>
      'Причина указана в блоке «Ваши выплаты».';

  @override
  String orderMoneySectionTitle(String title, String percent) {
    return '$title · $percent%';
  }

  @override
  String get orderMoneySectionUntitled => 'Этап';

  @override
  String get orderMoneySectionLoose => 'Другие пункты';

  @override
  String orderMoneySectionTodo(int n, String share) {
    return 'Выполните ещё $n пункт(а), и $share отправим на выплату.';
  }

  @override
  String orderMoneySectionWhenDone(String share) {
    return '$share переводится, как только пункты этапа выполнены.';
  }

  @override
  String orderMoneySectionWhenDelayed(String share) {
    return '$share переводится через 15 минут после завершения услуги.';
  }

  @override
  String get orderMoneySectionOpen => 'Выполняется';

  @override
  String get orderMoneySectionSending => 'Готово к выплате';

  @override
  String get orderMoneySectionReleased => 'Отправлено на выплату';

  @override
  String orderMoneySectionReleasedAt(String date) {
    return 'Отправлено на выплату · $date';
  }

  @override
  String get orderMoneySectionHeld => 'Удержано до рассмотрения жалобы';

  @override
  String get orderMoneySectionCancelled => 'Отменено';

  @override
  String orderMoneySectionToast(String title, String amount) {
    return '«$title» выполнен: $amount отправлено на выплату.';
  }

  @override
  String orderMoneySectionToastPlain(String amount) {
    return 'Этап выполнен: $amount отправлено на выплату.';
  }

  @override
  String orderMoneyLedgerGross(String gross, String commission) {
    return 'Всего $gross · комиссия −$commission';
  }

  @override
  String get orderMoneyPlanTitle => 'План выплат';

  @override
  String get orderMoneyPlanLead => 'Оплата клиента переводится вам по этапам.';

  @override
  String get orderMoneyPlanAccept => 'При принятии';

  @override
  String get orderMoneyPlanAcceptWhen =>
      'Переводится, как только вы примете заказ.';

  @override
  String get orderMoneyPlanSectionWhen =>
      'Переводится, когда пункты раздела выполнены.';

  @override
  String get orderMoneyPlanDelayedWhen =>
      'Переводится через 15 минут после завершения услуги.';

  @override
  String orderMoneyPlanExample(String price, String percent) {
    return 'Пример: при цене $price комиссия $percent%.';
  }

  @override
  String get orderMoneyPlanOpen => 'План выплат';

  @override
  String get ordersTitle => 'Мои заявки';

  @override
  String get ordersTabAll => 'Все';

  @override
  String get ordersTabActive => 'Активные';

  @override
  String get ordersTabCompleted => 'Завершённые';

  @override
  String get ordersStagePending => 'Ожидается подтверждение оплаты';

  @override
  String get ordersPhasePending => 'Ожидает оплаты';

  @override
  String get ordersPhasePaid => 'Оплачен';

  @override
  String get ordersPhaseInProgress => 'В работе';

  @override
  String get ordersPhaseReview => 'Отмена на рассмотрении';

  @override
  String get ordersPhaseCompleted => 'Завершён';

  @override
  String get ordersPhaseRated => 'Оценён';

  @override
  String get ordersPhaseCancelled => 'Отменён';

  @override
  String get ordersPhaseAccepting => 'Ждём, когда специалист примет заказ';

  @override
  String get ordersPhaseRefundPending => 'Идёт возврат';

  @override
  String get ordersPhaseRefunded => 'Деньги возвращены';

  @override
  String get ordersPhasePartlyRefunded => 'Часть денег возвращена';

  @override
  String get ordersLeadRefundPending =>
      'Выбран полный возврат. Его вручную проводит оператор; статус обновится здесь.';

  @override
  String get ordersLeadRefunded =>
      'Заказ закрыт: оплаченная сумма возвращена полностью.';

  @override
  String get ordersStepRequest => 'Запрос';

  @override
  String get ordersStepPayment => 'Оплата';

  @override
  String get ordersStepWork => 'В работе';

  @override
  String get ordersStepDone => 'Готово';

  @override
  String ordersStepCount(int n) {
    return '$n/4';
  }

  @override
  String get ordersStageTextMatching => 'Подбирается специалист';

  @override
  String get ordersStageTextWork => 'Специалист работает';

  @override
  String get ordersEmptyText =>
      'Когда вы закажете услугу, здесь можно будет следить за каждым этапом заявки.';

  @override
  String get ordersEmptyTab => 'В этом разделе заявок нет';

  @override
  String get ordersWaitNote =>
      'Когда статус изменится, вы увидите это здесь. Если есть вопросы, напишите в поддержку.';

  @override
  String get ordersPriceSafe => 'Под гарантией Tezkor Himoya';

  @override
  String get ordersOpenChat => 'Открыть чат';

  @override
  String get ordersViewChat => 'Посмотреть чат';

  @override
  String get ordersChatReadOnly =>
      'Заказ завершён. Чат доступен только для чтения.';

  @override
  String get ordersCancel => 'Отменить';

  @override
  String get ordersCancelTitle => 'Отмена покупки';

  @override
  String get ordersCancelLead =>
      'Запрос и оплата будут отменены. Деньги не списаны.';

  @override
  String get ordersCancelPaidLead =>
      'Заказ будет отменён. О дальнейших шагах по оплате сообщим отдельно.';

  @override
  String get ordersReason => 'Причина';

  @override
  String get ordersReasonHint => 'Например: передумал';

  @override
  String get ordersCancelConfirm => 'Да, отменить';

  @override
  String get ordersCancelling => 'Отмена…';

  @override
  String get ordersKeep => 'Назад';

  @override
  String get ordersMissingTitle => 'Заказ не найден';

  @override
  String get ordersMissingText =>
      'Этого заказа нет в вашем списке. Вернитесь к списку и выберите заказ снова.';

  @override
  String get ordersBackToList => 'Мои заказы услуг';

  @override
  String get ordersRefresh => 'Обновить';

  @override
  String get ordersFactsTitle => 'О заказе';

  @override
  String get ordersFactStatus => 'Статус';

  @override
  String get ordersFactPackage => 'Пакет';

  @override
  String get ordersFactSellerPhone => 'Телефон специалиста';

  @override
  String get ordersPhoneHidden => 'Откроется после оплаты';

  @override
  String get ordersPhoneServiceClosed => 'Услуга завершена. Номер скрыт.';

  @override
  String get ordersFactChannel => 'Связь';

  @override
  String get ordersFactTime => 'Удобное время';

  @override
  String get ordersFactNote => 'Ваш комментарий';

  @override
  String get ordersFactContactSpeed => 'Скорость связи';

  @override
  String get ordersChannelChat => 'Чат';

  @override
  String get ordersChannelAudio => 'Аудиозвонок';

  @override
  String get ordersChannelVideo => 'Видеозвонок';

  @override
  String get ordersChannelMeeting => 'Встреча';

  @override
  String get ordersOptionsTitle => 'Выбранные опции';

  @override
  String get ordersOption => 'Опция';

  @override
  String get ordersAwaitingOver =>
      'Специалист не ответил вовремя. Заказом займётся оператор Tezkor Himoya.';

  @override
  String get ordersAwaitingPaid =>
      'Оплата получена полностью. Больше платить не нужно. Когда специалист примет заказ, откроется защищённый чат.';

  @override
  String get ordersReplacementTitle => 'Заказ передан другому специалисту';

  @override
  String get ordersReplacementPaymentKept =>
      'Оплата остаётся в силе. Доплачивать не нужно.';

  @override
  String get ordersReplacementPrivacy =>
      'Новый специалист не увидит прежний чат.';

  @override
  String get ordersReplacementChatLater =>
      'Когда специалист примет заказ, откроются новый чат и звонки.';

  @override
  String get ordersStartWaitClient => 'Ждём, когда специалист начнёт работу';

  @override
  String get ordersDeadlinePaused => 'Срок приостановлен';

  @override
  String get ordersDeadlinePausedText =>
      'Пока запрос на отмену рассматривается, время не идёт.';

  @override
  String ordersDueOn(String date) {
    return 'Сдать до: $date';
  }

  @override
  String get ordersOverdue => 'Срок истёк';

  @override
  String ordersPayLeadOnline(String provider) {
    return 'Завершите оплату на странице $provider. После подтверждения провайдера запрос уйдёт специалисту.';
  }

  @override
  String ordersPayProceed(String provider) {
    return 'Оплатить через $provider';
  }

  @override
  String get ordersSupPending => 'Ожидается доплата';

  @override
  String get ordersSupPendingText =>
      'Специалист запросил доплату за дополнительную опцию. До оплаты работа приостановлена.';

  @override
  String get ordersSupApproved => 'Доплата подтверждена';

  @override
  String get ordersSupApprovedText =>
      'Новая итоговая цена вступила в силу, работа продолжается.';

  @override
  String get ordersSupRejected => 'Доплата отклонена';

  @override
  String get ordersSupRejectedText =>
      'Работа продолжается на прежних условиях.';

  @override
  String get ordersSupEscalated => 'Доплата передана оператору';

  @override
  String get ordersSupEscalatedText =>
      'Запрос не оплачен вовремя. Теперь вопрос решит оператор.';

  @override
  String get ordersSupExpired => 'Срок доплаты истёк';

  @override
  String get ordersSupExpiredText => 'Запрос не оплачен вовремя.';

  @override
  String get ordersSupCancelled => 'Доплата отменена';

  @override
  String get ordersSupCancelledText => 'Оператор заменил или отменил запрос.';

  @override
  String get ordersSupAmount => 'Сумма доплаты';

  @override
  String get ordersSupNewTotal => 'Новая итоговая цена';

  @override
  String get ordersSupOptions => 'Дополнительные опции';

  @override
  String ordersSupPay(String provider) {
    return 'Оплатить через $provider';
  }

  @override
  String get ordersResultTitle => 'Результат работы';

  @override
  String get ordersResultFile => 'Файл результата';

  @override
  String get ordersResultDownload => 'Скачать';

  @override
  String get ordersResultFailed =>
      'Не удалось скачать файл. Попробуйте ещё раз.';

  @override
  String get ordersRatingTitle => 'Оцените работу';

  @override
  String get ordersRatingLead =>
      'Оценка доступна 15 минут после завершения. Оценка 1–2 отправляется в отдел качества как жалоба.';

  @override
  String ordersRatingGiven(int n) {
    return 'Ваша оценка: $n / 5';
  }

  @override
  String get ordersRatingThanks => 'Спасибо! Оценка принята.';

  @override
  String get ordersRatingComplaintMade =>
      'Ваша низкая оценка передана в отдел качества. Оператор свяжется с вами.';

  @override
  String get ordersRatingClosed => 'Время на оценку (15 минут) истекло.';

  @override
  String get ordersRatingError =>
      'Не удалось отправить оценку. Попробуйте ещё раз.';

  @override
  String ordersRatingStar(int n) {
    return '$n из 5';
  }

  @override
  String get ordersRatingLabel1 => 'Очень плохо';

  @override
  String get ordersRatingLabel2 => 'Плохо';

  @override
  String get ordersRatingLabel3 => 'Средне';

  @override
  String get ordersRatingLabel4 => 'Хорошо';

  @override
  String get ordersRatingLabel5 => 'Отлично';

  @override
  String get ordersRatingCommentLabel => 'Отзыв';

  @override
  String get ordersRatingLowHint =>
      'Комментарий уйдёт в отдел качества вместе с жалобой.';

  @override
  String get ordersRatingLowPh => 'Что пошло не так?';

  @override
  String get ordersRatingCommentPh => 'Ваше мнение о специалисте';

  @override
  String get ordersRatingSubmit => 'Отправить оценку';

  @override
  String get ordersRatingSending => 'Отправляем…';

  @override
  String ordersRatingLeft(String time) {
    return 'На оценку осталось $time';
  }

  @override
  String get ordersComplaintLead => 'Есть претензия к качеству услуги?';

  @override
  String get ordersComplaintOpen => 'Пожаловаться';

  @override
  String get ordersComplaintTitle => 'Причина жалобы';

  @override
  String get ordersComplaintAsk => 'Что пошло не так?';

  @override
  String get ordersComplaintExample =>
      'Например: результат не такой, как договорились, или сорван срок.';

  @override
  String ordersComplaintHint(int n) {
    return 'Не меньше $n символов. Жалобу рассмотрит оператор Tezkor Himoya.';
  }

  @override
  String get ordersComplaintSend => 'Отправить жалобу';

  @override
  String get ordersComplaintSending => 'Отправляем…';

  @override
  String get ordersComplaintCancel => 'Отмена';

  @override
  String get ordersComplaintPending =>
      'Оператор рассматривает вашу жалобу. До решения специалист не получит оплату.';

  @override
  String get ordersComplaintClosed => 'Время на жалобу истекло.';

  @override
  String get ordersComplaintError =>
      'Не удалось отправить жалобу. Попробуйте ещё раз.';

  @override
  String get ordersReviewProblemTitle => 'Возникла проблема?';

  @override
  String get ordersReviewProblemLead =>
      'Если работу нельзя продолжить, запросите отмену. Оператор рассмотрит запрос.';

  @override
  String get ordersReviewRequest => 'Запросить отмену';

  @override
  String get ordersReviewDialogTitle => 'Запрос на отмену заказа';

  @override
  String get ordersReviewDialogLead =>
      'Оплаченную работу нельзя отменить самостоятельно. Подробно опишите причину. Оператор рассмотрит её, а до решения срок приостанавливается.';

  @override
  String get ordersReviewReason => 'Причина';

  @override
  String ordersReviewReasonShort(int n) {
    return 'Опишите причину подробнее: не меньше $n символов.';
  }

  @override
  String get ordersReviewSubmit => 'Отправить запрос';

  @override
  String get ordersReviewSending => 'Отправляем…';

  @override
  String get ordersReviewError =>
      'Не удалось отправить запрос. Попробуйте ещё раз.';

  @override
  String get ordersReviewAlreadyOpen =>
      'По этому заказу запрос на отмену уже открыт.';

  @override
  String get ordersReviewTitle => 'Запрос на отмену рассматривается';

  @override
  String get ordersReviewBySeller =>
      'Специалист попросил отменить заказ. Оператор свяжется с обеими сторонами. Срок приостановлен.';

  @override
  String get ordersReviewByMe =>
      'Ваш запрос отправлен оператору. До решения срок приостановлен.';

  @override
  String get ordersReviewReasonLabel => 'Причина';

  @override
  String ordersReviewSent(String date) {
    return 'Отправлено: $date';
  }

  @override
  String get ordersReviewResolvedTitle => 'Решение по запросу на отмену';

  @override
  String get ordersReviewResolvedNote => 'Комментарий оператора';

  @override
  String ordersReviewNewPrice(String price) {
    return 'Новая цена: $price';
  }

  @override
  String get ordersReviewDiscussionText =>
      'Решение обсуждается в отдельном чате. Основной чат не меняется.';

  @override
  String get ordersReviewDiscussionOpen => 'Открыть чат с оператором';

  @override
  String get ordersReviewDiscussionClosed =>
      'Оператор закрыл обсуждение. Историю можно читать, новые сообщения отправить нельзя.';

  @override
  String get ordersReviewDiscussionHistory => 'История обсуждения';

  @override
  String get ordersOutcomeContinue => 'Работа продолжается.';

  @override
  String get ordersOutcomeNewPrice => 'Для заказа установлена новая цена.';

  @override
  String get ordersOutcomeCancel => 'Заказ отменён.';

  @override
  String get ordersOutcomeReassign => 'Заказ передан другому специалисту.';

  @override
  String get ordersOutcomeRefund => 'Начат возврат денег.';

  @override
  String get ordersOutcomeOther => 'Подробности решения смотрите в заказе.';

  @override
  String get ordersCancelledTitle => 'Этот заказ закрыт';

  @override
  String get ordersCancelledText =>
      'По тому же вопросу можно выбрать другого специалиста в каталоге.';

  @override
  String get ordersCancelledFind => 'Найти другого специалиста';

  @override
  String ordersHoursLeft(int h, int m) {
    return 'Осталось $h ч $m мин';
  }

  @override
  String ordersMinutesLeft(int m) {
    return 'Осталось $m мин';
  }

  @override
  String get ordersTimeUp => 'Время вышло';

  @override
  String get ordersPaused => 'Работа приостановлена';

  @override
  String get ordersRework => 'На доработке';

  @override
  String get ordersFileOpenFailed => 'Не удалось открыть файл.';

  @override
  String get ordersStatusNew => 'Новый';

  @override
  String get ordersStatusWaitingInfo => 'Ожидаются сведения';

  @override
  String get ordersStatusWaitingDocs => 'Ожидаются документы';

  @override
  String get ordersStatusWaitingPayment => 'Ожидает оплаты';

  @override
  String get ordersStatusPendingPayment => 'Ожидает оплаты';

  @override
  String get ordersStatusPaymentPending => 'Ожидает оплаты';

  @override
  String get ordersStatusFullPaymentRequired => 'Ожидает полной оплаты';

  @override
  String get ordersStatusPending => 'Ждём ответа специалиста';

  @override
  String get ordersStatusCancellationReview => 'Отмена на рассмотрении';

  @override
  String get ordersStatusSellerSelection => 'Подбор специалиста';

  @override
  String get ordersStatusSentToSeller => 'Отправлен специалисту';

  @override
  String get ordersStatusPaid => 'Оплачен';

  @override
  String get ordersStatusAccepted => 'Принят';

  @override
  String get ordersStatusStarted => 'Работа начата';

  @override
  String get ordersStatusInProgress => 'В работе';

  @override
  String get ordersStatusResultReady => 'Результат готов';

  @override
  String get ordersStatusQualityCheck => 'На проверке качества';

  @override
  String get ordersStatusDelivered => 'Передан';

  @override
  String get ordersStatusClientConfirmation => 'Ждёт вашего подтверждения';

  @override
  String get ordersStatusCompleted => 'Завершён';

  @override
  String get ordersStatusRated => 'Оценён';

  @override
  String get ordersStatusLost => 'Не состоялся';

  @override
  String get ordersStatusCancelled => 'Отменён';

  @override
  String get ordersStatusDeclined => 'Отклонён';

  @override
  String get ordersStatusResolutionRequired => 'Ожидает решения';

  @override
  String get ordersStatusRefundPending => 'Идёт возврат';

  @override
  String get ordersStatusRefunded => 'Возвращён';

  @override
  String get ordersStatusReassigned => 'Передан другому специалисту';

  @override
  String get ordersResolutionTitle => 'Состояние заказа';

  @override
  String get ordersResolutionTitleChoose => 'Продолжаем работу по заказу';

  @override
  String get ordersResolutionTitleRefund => 'Деньги возвращаются';

  @override
  String get ordersResolutionTitleClosed => 'Заказ закрыт';

  @override
  String get ordersResolutionTitleReassign => 'Новый специалист';

  @override
  String get ordersResolutionTitleExpired => 'Срок выбора истёк';

  @override
  String get ordersResolutionLeadChoose =>
      'Выбранный специалист сейчас не может принять заказ. Ваша оплата сохраняется. Выберите, как продолжить.';

  @override
  String get ordersResolutionLeadRefund => 'Возврат средств.';

  @override
  String get ordersResolutionLeadClosed =>
      'Выбран полный возврат. Этот заказ закрыт.';

  @override
  String get ordersResolutionLeadReassign =>
      'Заказ тот же, меняется только специалист.';

  @override
  String get ordersResolutionLeadWorking =>
      'Оператор Tezkor Himoya занимается вашим заказом. Новости появятся здесь.';

  @override
  String get ordersResolutionExpired =>
      'Срок выбора истёк. Оператор свяжется с вами.';

  @override
  String ordersResolutionDeadline(String time) {
    return 'Осталось на выбор: $time';
  }

  @override
  String get ordersResolutionFromOperator => 'От оператора Tezkor Himoya';

  @override
  String get ordersResolutionChooseLabel => 'Выберите, как продолжить';

  @override
  String get ordersResolutionChoiceReassign => 'Другой специалист';

  @override
  String get ordersResolutionChoiceRefund => 'Полный возврат';

  @override
  String get ordersResolutionChoiceTextReassign =>
      'Будет назначен другой подходящий специалист. Заказ, чат и документы сохранятся.';

  @override
  String get ordersResolutionChoiceTextRefund =>
      'Заказ закроется, оплаченная сумма вернётся полностью.';

  @override
  String get ordersResolutionChoiceMetaReassign => 'Без доплаты';

  @override
  String get ordersResolutionConfirmReassign => 'Выбрать другого специалиста?';

  @override
  String get ordersResolutionConfirmRefund => 'Выбрать полный возврат?';

  @override
  String get ordersResolutionConfirmTextReassign =>
      'Будет выбран наиболее подходящий специалист, кроме прежнего.';

  @override
  String get ordersResolutionConfirmTextRefund =>
      'Заказ закроется, оплаченная сумма вернётся полностью.';

  @override
  String get ordersResolutionSubmitReassign => 'Другой специалист';

  @override
  String get ordersResolutionSubmitRefund => 'Выбрать возврат';

  @override
  String get ordersResolutionBack => 'Назад';

  @override
  String get ordersResolutionNote => 'Комментарий';

  @override
  String get ordersResolutionNotePh => 'Что важно знать оператору';

  @override
  String get ordersResolutionError => 'Не удалось отправить выбор';

  @override
  String get ordersResolutionLost =>
      'Ответ не пришёл. Ваш выбор будет отправлен ещё раз без изменений.';

  @override
  String get ordersResolutionRefundAmount => 'Сумма возврата';

  @override
  String get ordersResolutionNotCharged => 'Деньги не списаны';

  @override
  String get ordersResolutionSumPaid =>
      'Сумма, оплаченная по этому заказу. Точную сумму подтвердит платёжная система.';

  @override
  String get ordersResolutionSumBackend =>
      'Эта сумма вернётся полностью. Возврат вручную проводит оператор.';

  @override
  String get ordersResolutionRefundNone =>
      'По этому заказу деньги ещё не списывались, поэтому возвращать нечего.';

  @override
  String get ordersResolutionRefundSteps => 'Этапы возврата';

  @override
  String get ordersResolutionStepRequested => 'Запрос принят';

  @override
  String get ordersResolutionStepProcessing => 'Обрабатывается';

  @override
  String get ordersResolutionStepRefunded => 'Возвращено';

  @override
  String get ordersResolutionStepRejected => 'Отклонено';

  @override
  String get ordersResolutionRefundWait =>
      'Возврат вручную проводит оператор. Статус обновится здесь сам.';

  @override
  String get ordersResolutionManualText =>
      'Деньги вернёт оператор вручную. Статус будет обновляться здесь.';

  @override
  String get ordersResolutionRefundDone =>
      'Деньги возвращены полностью. Зачисление на карту может занять время в зависимости от банка.';

  @override
  String get ordersResolutionRefundRejected =>
      'Возврат не прошёл. Оператор свяжется с вами и решит вопрос.';

  @override
  String ordersResolutionUpdated(String time) {
    return 'Обновлено: $time';
  }

  @override
  String get ordersResolutionReassignSteps =>
      'Этапы назначения нового специалиста';

  @override
  String get ordersResolutionRstepChosen => 'Выбор принят';

  @override
  String get ordersResolutionRstepSearching => 'На рассмотрении';

  @override
  String ordersResolutionRstepFound(String name) {
    return 'Назначен: $name';
  }

  @override
  String get ordersResolutionRstepContinue => 'Работа продолжается';

  @override
  String get ordersResolutionReassignWait =>
      'Оператор Tezkor Himoya рассматривает ваш запрос. Как только будут новости, вы увидите их здесь и в уведомлении.';

  @override
  String get ordersResolutionReassignGoing =>
      'Назначен новый специалист. Заказ продолжается как обычно.';

  @override
  String get ordersResolutionClosedOrder => 'Заказ закрыт';

  @override
  String get ordersResolutionClosedChatRead => 'Чат только для чтения';

  @override
  String get ordersResolutionClosedChatOpen => 'История чата сохранена';

  @override
  String get ordersResolutionClosedChat => 'Чат закрыт';

  @override
  String get ordersResolutionClosedCalls => 'Звонки отключены';

  @override
  String get ordersResolutionClosedServices =>
      'Услуги по этому заказу остановлены';

  @override
  String get ordersDetailTitle => 'Заказ';

  @override
  String get ordersPayMethod => 'Способ оплаты';

  @override
  String get ordersPayAmount => 'Сумма к оплате';

  @override
  String get ordersEmptyTitle => 'У вас пока нет заявок';

  @override
  String get ordersEmptyCta => 'Посмотреть услуги';

  @override
  String get ordersCase => 'ДЕЛО';

  @override
  String get ordersCaseAssigning => 'Назначается';

  @override
  String get ordersRowSpecialist => 'Специалист';

  @override
  String get ordersRowDetails => 'Детали заказа';

  @override
  String get ordersRowPayment => 'Оплата';

  @override
  String get ordersRowHistory => 'История заказа';

  @override
  String ordersCreatedAt(String date) {
    return 'Заказ оформлен: $date';
  }

  @override
  String get ordersHistoryCreated => 'Заказ оформлен';

  @override
  String get ordersHistoryStarted => 'Работа начата';

  @override
  String get ordersHistoryResultLater => 'Результат появится здесь';

  @override
  String get ordersRequestShort =>
      'Tezkor Himoya подберёт подходящего специалиста';

  @override
  String get ordersAwaitingShort => 'После принятия откроется чат';

  @override
  String get ordersPayWaitShort => 'Обновите или напишите в поддержку';

  @override
  String get ordersPayCheckingOld => 'Статус оплаты проверяется';

  @override
  String get ordersPayNowTitle => 'Завершите оплату';

  @override
  String get ordersChooseTitle => 'Как продолжим?';

  @override
  String get ordersChooseShort => 'Специалист не смог принять заказ';

  @override
  String get ordersChoose => 'Выбрать';

  @override
  String get ordersResolvingShort => 'Этим занимается оператор Tezkor Himoya';

  @override
  String get ordersStartWaitShort => 'Срок сдачи пойдёт с начала работы';

  @override
  String get ordersPausedShort => 'До подтверждения доплаты';

  @override
  String ordersRateLeft(String time) {
    return 'Оценить · осталось $time';
  }

  @override
  String ordersDueDays(int n) {
    return '$n дн.';
  }

  @override
  String ordersDueHours(int n) {
    return '$n ч';
  }

  @override
  String ordersDueMinutes(int n) {
    return '$n мин';
  }

  @override
  String get ordersPayFailedShort => 'Оплата не прошла';

  @override
  String get ordersCancelProblemLead =>
      'Если вы передумали, заказ можно отменить.';

  @override
  String get ordersOptional => 'Необязательно';

  @override
  String get ordersReviewReasonHint => 'Подробно опишите, что случилось';

  @override
  String get ordersSpeedWithin15Min => 'В течение 15 минут';

  @override
  String get ordersSpeedWithin1Hour => 'В течение часа';

  @override
  String get ordersSpeedToday => 'Сегодня';

  @override
  String get ordersSpeedTomorrow => 'Завтра';

  @override
  String get ordersCallAudio => 'Аудиозвонок';

  @override
  String get ordersCallVideo => 'Видеозвонок';

  @override
  String get ordersCallAudioShort => 'Аудио';

  @override
  String get ordersCallVideoShort => 'Видео';

  @override
  String get ordersCallPeer => 'Специалист';

  @override
  String get ordersCallFailed =>
      'Не удалось начать звонок. Попробуйте ещё раз.';

  @override
  String get ordersCallUnavailable =>
      'По этому заказу пока нельзя позвонить. Напишите в чат, специалист ответит.';

  @override
  String get ordersCallEndCurrentTitle => 'Текущий звонок завершится';

  @override
  String get ordersCallEndCurrentText =>
      'Одновременно идёт только один звонок. Если позвонить специалисту, текущий разговор завершится.';

  @override
  String get ordersCallEndCurrentConfirm => 'Завершить и позвонить';

  @override
  String get ordersTimelineTitle => 'Ход работы';

  @override
  String get ordersBadgePaid => 'Оплата под защитой';

  @override
  String get ordersBadgeChat => 'Защищённый чат';

  @override
  String get ordersPriceLabel => 'Стоимость услуги';

  @override
  String get ordersPriceUnpaid => 'Ещё не оплачено';

  @override
  String get ordersTimelineEstimated => 'ориентировочно';

  @override
  String get ordersTimelineWaiting => 'Ожидается';

  @override
  String get ordersCallRound => 'Позвонить';

  @override
  String get ordersCallChoose => 'Как позвонить?';

  @override
  String get ordersSearchHints =>
      'Номер заявки или название услуги\nНомер или услуга\nПоиск';

  @override
  String get ordersSearchEmpty => 'Такая заявка не найдена';

  @override
  String get ordersFilterTitle => 'Какие заявки показать';

  @override
  String get ordersSpecialistPending => 'Подбираем специалиста';

  @override
  String get ordersPillRequest => 'Рассматривается';

  @override
  String get ordersPillPay => 'Ожидает оплаты';

  @override
  String get ordersPillPaid => 'Оплачено';

  @override
  String get ordersPillPayCheck => 'Проверка оплаты';

  @override
  String get ordersPillAwaiting => 'Ждём специалиста';

  @override
  String get ordersPillChoose => 'Нужен ваш выбор';

  @override
  String get ordersPillResolving => 'Решается';

  @override
  String get ordersPillStarting => 'Скоро начнётся';

  @override
  String get ordersPillWorking => 'В работе';

  @override
  String get ordersPillPaused => 'Приостановлена';

  @override
  String get ordersPillOverdue => 'Срок истёк';

  @override
  String get ordersPillResult => 'Результат готов';

  @override
  String get ordersPillReview => 'На рассмотрении';

  @override
  String get ordersPillRate => 'Оцените';

  @override
  String get ordersPillDone => 'Завершена';

  @override
  String get ordersPillCancelled => 'Отменена';

  @override
  String get ordersPillRefunding => 'Возврат средств';

  @override
  String get ordersPillRefunded => 'Средства возвращены';

  @override
  String get ordersLeadHandover => 'Передана новому специалисту';

  @override
  String get organizationTitle => 'Организация';

  @override
  String get organizationListTitle => 'Моя организация';

  @override
  String get organizationLead =>
      'Управляйте адвокатской организацией и её участниками.';

  @override
  String get organizationCreate => 'Новая организация';

  @override
  String get organizationEmpty => 'Пока нет организации';

  @override
  String get organizationEmptyText =>
      'Создайте организацию, чтобы добавлять участников и сотрудников.';

  @override
  String get organizationName => 'Название';

  @override
  String get organizationNameRequired => 'Укажите название организации';

  @override
  String get organizationType => 'Тип';

  @override
  String get organizationTypeAdvocates => 'Адвокатская организация';

  @override
  String get organizationPhone => 'Телефон';

  @override
  String get organizationInn => 'ИНН';

  @override
  String get organizationRegion => 'Регион';

  @override
  String get organizationAddress => 'Адрес';

  @override
  String get organizationOptional => 'необязательно';

  @override
  String get organizationCreated => 'Организация создана';

  @override
  String get organizationCreateFailed => 'Организация не создана';

  @override
  String get organizationStatusPending => 'На проверке';

  @override
  String get organizationStatusVerified => 'Подтверждена';

  @override
  String get organizationStatusRejected => 'Отклонена';

  @override
  String get organizationStatusActive => 'Активна';

  @override
  String get organizationStatusInactive => 'Неактивна';

  @override
  String get organizationStatusSuspended => 'Приостановлена';

  @override
  String get organizationStatusOwner => 'Владелец';

  @override
  String get organizationStatusMember => 'Участник';

  @override
  String get organizationStatusAdmin => 'Администратор';

  @override
  String get organizationManage => 'Панель управления';

  @override
  String get organizationMembers => 'Участники';

  @override
  String organizationSumMembers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count участника',
      many: '$count участников',
      few: '$count участника',
      one: '$count участник',
    );
    return '$_temp0';
  }

  @override
  String organizationSumVerified(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count подтверждены',
      many: '$count подтверждены',
      few: '$count подтверждены',
      one: '$count подтверждён',
    );
    return '$_temp0';
  }

  @override
  String organizationSumOrders(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count активного заказа',
      many: '$count активных заказов',
      few: '$count активных заказа',
      one: '$count активный заказ',
    );
    return '$_temp0';
  }

  @override
  String organizationSumCases(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count дела',
      many: '$count дел',
      few: '$count дела',
      one: '$count дело',
    );
    return '$_temp0';
  }

  @override
  String organizationSumUrgent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count срочн.',
    );
    return '$_temp0';
  }

  @override
  String get organizationWorkload => 'Загрузка сотрудников';

  @override
  String get organizationMembersHint =>
      'Нажмите на участника, чтобы открыть его услуги и нагрузку.';

  @override
  String get organizationNoMembers => 'В организации пока нет участников.';

  @override
  String get organizationActiveTitle => 'Активные дела';

  @override
  String get organizationTabOrders => 'Заказы';

  @override
  String get organizationTabCases => 'Дела';

  @override
  String get organizationTabUrgent => 'Срочные';

  @override
  String get organizationNoWorks => 'В этом разделе нет активных дел.';

  @override
  String get organizationVerApproved => 'Проверен';

  @override
  String get organizationVerPending => 'Ожидает проверки';

  @override
  String get organizationVerRejected => 'Отклонён';

  @override
  String get organizationTypeAdvokat => 'Адвокат';

  @override
  String get organizationTypeYurist => 'Юрист';

  @override
  String get organizationUnrated => 'Пока без оценок';

  @override
  String organizationMemberLoad(int orders, int cases, int urgent) {
    return 'Заказы: $orders · дела: $cases · срочные: $urgent';
  }

  @override
  String get organizationKindOrder => 'Заказ';

  @override
  String get organizationKindCase => 'Дело';

  @override
  String get organizationKindUrgent => 'Срочный запрос';

  @override
  String get organizationKindDocument => 'Запрос документа';

  @override
  String get organizationWorkPending => 'Ожидает';

  @override
  String get organizationWorkPendingPayment => 'Ожидает оплаты';

  @override
  String get organizationWorkInProgress => 'В работе';

  @override
  String get organizationWorkPaid => 'Оплачен';

  @override
  String get organizationWorkActive => 'Активен';

  @override
  String get organizationWorkCompleted => 'Завершён';

  @override
  String get organizationWorkCancelled => 'Отменён';

  @override
  String get organizationWorkClaimed => 'Взят';

  @override
  String get organizationWorkOpen => 'Открыт';

  @override
  String get organizationWorkUntitled => 'Дело';

  @override
  String get organizationDetailId => 'Номер';

  @override
  String get organizationDetailKind => 'Тип';

  @override
  String get organizationDetailStatus => 'Статус';

  @override
  String get organizationDetailMember => 'Ответственный';

  @override
  String get organizationDetailClient => 'Клиент';

  @override
  String get organizationDetailAmount => 'Сумма';

  @override
  String get organizationDetailCreated => 'Создано';

  @override
  String get organizationDetailUpdated => 'Обновлено';

  @override
  String get organizationFilterMember => 'Сотрудник';

  @override
  String get organizationFilterStatus => 'Статус';

  @override
  String get organizationAllMembers => 'Все сотрудники';

  @override
  String get organizationAllStatuses => 'Все статусы';

  @override
  String organizationTotal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Всего: $count',
    );
    return '$_temp0';
  }

  @override
  String get organizationAddMember => 'Добавить участника';

  @override
  String get organizationAddSearch => 'Имя или телефон';

  @override
  String get organizationAddPickTitle => 'Кого добавить?';

  @override
  String get organizationAddChange => 'Выбрать другого';

  @override
  String get organizationAddRole => 'Должность';

  @override
  String get organizationAddRoleHint => 'Например, старший юрист';

  @override
  String get organizationAddDone => 'Участник добавлен';

  @override
  String get organizationAddFailed => 'Участник не добавлен';

  @override
  String get organizationAddEmpty => 'Никого не найдено';

  @override
  String get organizationAddPickRequired => 'Выберите, кого добавить';

  @override
  String get organizationAddDenied =>
      'Вы не можете добавлять участников в эту организацию.';

  @override
  String get organizationNotOwnerNote =>
      'Вы не владелец этой организации. Виден только список участников.';

  @override
  String get organizationMemberKicker => 'Участник организации';

  @override
  String get organizationTabServices => 'Услуги';

  @override
  String get organizationTabWorkload => 'Нагрузка';

  @override
  String get organizationMemberNotFound => 'Участник не найден';

  @override
  String get organizationMemberNotFoundText =>
      'Этого специалиста нет среди участников вашей организации.';

  @override
  String get organizationServicesLead =>
      'Вы управляете услугами участника: цена, статус и удаление. Правила участник принимает сам.';

  @override
  String get organizationInviteTitle => 'Приглашение в организацию';

  @override
  String get organizationInviteText =>
      'Адвокатское формирование приглашает вас стать участником.';

  @override
  String organizationInviteTextNamed(String name) {
    return '«$name» приглашает вас стать участником.';
  }

  @override
  String organizationInviteRole(String title) {
    return 'Должность: $title';
  }

  @override
  String get organizationInviteAccept => 'Принять';

  @override
  String get organizationInviteDecline => 'Отклонить';

  @override
  String get organizationInviteDeclineTitle => 'Отклонить приглашение?';

  @override
  String get organizationInviteDeclineText =>
      'Организация сможет пригласить вас снова.';

  @override
  String get organizationInviteAccepted => 'Вы стали участником организации';

  @override
  String get organizationInviteDeclined => 'Приглашение отклонено';

  @override
  String get paymentsTitle => 'Тарифы';

  @override
  String get paymentsAiRules =>
      'Если повысите тариф, он заработает сразу, и вы доплатите только разницу за оставшиеся дни.\nЕсли понизите тариф, он сменится в конце текущего периода.\nДаже при подписке на 6 или 12 месяцев запросы и анализы обновляются каждые 30 дней.';

  @override
  String get paymentsOtherTitle => 'Другие тарифы';

  @override
  String get paymentsOtherSubtitle => 'Все остальные подписки платформы.';

  @override
  String get paymentsPersonalSos =>
      'С тарифом «Личный адвокат» открывается и срочная помощь. Нажмите кнопку, и дежурный адвокат свяжется с вами.';

  @override
  String get paymentsPersonalEmpty => 'Тарифов «Личный адвокат» пока нет.';

  @override
  String get paymentsTerm => 'Срок';

  @override
  String get paymentsTerm1 => '1 мес';

  @override
  String get paymentsTerm6 => '6 мес';

  @override
  String get paymentsTerm12 => '1 год';

  @override
  String get paymentsUpfront => 'Оплатить год сразу';

  @override
  String paymentsPerMonth(String amount) {
    return '$amount / мес';
  }

  @override
  String paymentsTotalNote(int months, String total) {
    return 'За $months мес итого $total';
  }

  @override
  String get paymentsFree => 'Бесплатно';

  @override
  String get paymentsCurrent => 'Текущий тариф';

  @override
  String get paymentsRecommended => 'Рекомендуем';

  @override
  String get paymentsChoose => 'Выбрать тариф';

  @override
  String paymentsPromoNote(String title, String amount, String was) {
    return '$title: $amount (вместо $was)';
  }

  @override
  String get paymentsPromoTitle => 'Акция';

  @override
  String paymentsPromoUntil(String date) {
    return 'Действует до $date';
  }

  @override
  String get paymentsEmptyTitle => 'Тарифов пока нет';

  @override
  String get paymentsMyPlan => 'Мой тариф';

  @override
  String get paymentsNoPlan => 'Нет активного тарифа';

  @override
  String get paymentsNoPlanHint => 'Сейчас тариф не подключён.';

  @override
  String get paymentsMyPlanError =>
      'Не удалось загрузить данные о текущем тарифе.';

  @override
  String get paymentsRenewTitle => 'Продление';

  @override
  String get paymentsRenewOn => 'Продлевается автоматически';

  @override
  String get paymentsRenewOff => 'Продление отключено';

  @override
  String paymentsRenewNextOn(String date) {
    return 'Следующее списание $date. Отменить можно в любой момент, оплаченный период сохранится.';
  }

  @override
  String get paymentsRenewNext =>
      'Отменить можно в любой момент, оплаченный период сохранится.';

  @override
  String paymentsRenewEndsOn(String date) {
    return 'Тариф закончится $date, повторных списаний не будет.';
  }

  @override
  String get paymentsRenewEnds =>
      'Тариф закончится после оплаченного периода, повторных списаний не будет.';

  @override
  String get paymentsCancelButton => 'Отменить подписку';

  @override
  String get paymentsCancelTitle => 'Отменить подписку?';

  @override
  String paymentsCancelTextUntil(String date) {
    return 'Автопродление отключится. Тариф действует до $date, больше ничего не списывается.';
  }

  @override
  String get paymentsCancelText =>
      'Автопродление отключится. Тариф действует до конца оплаченного периода, больше ничего не списывается.';

  @override
  String get paymentsCancelConfirm => 'Отменить подписку';

  @override
  String get paymentsCancelKeep => 'Оставить подписку';

  @override
  String paymentsCancelDoneUntil(String date) {
    return 'Подписка отменена и не продлится. Тариф действует до $date.';
  }

  @override
  String get paymentsCancelDone =>
      'Подписка отменена и не продлится. Тариф действует до конца оплаченного периода.';

  @override
  String get paymentsUsageUnavailable => 'Недоступно';

  @override
  String get paymentsUsageUnlimited => 'Без лимита';

  @override
  String get paymentsUsageLimited => 'С лимитом';

  @override
  String paymentsUsageUsed(int used, int limit) {
    return 'Использовано $used из $limit';
  }

  @override
  String paymentsUsageRemaining(int count) {
    return 'Осталось $count';
  }

  @override
  String get paymentsResetsEvery30 => 'Обновляется каждые 30 дней';

  @override
  String paymentsResetsNext(String date) {
    return 'Обновляется каждые 30 дней · следующее $date';
  }

  @override
  String get paymentsFeatureOther => 'Другая возможность';

  @override
  String get paymentsFeatureAiRequests => 'Запросы к ИИ';

  @override
  String get paymentsFeatureDocAnalysis => 'Анализ документов';

  @override
  String get paymentsFeatureHistoryDays => 'Хранение истории';

  @override
  String get paymentsFeatureExport => 'Экспорт';

  @override
  String get paymentsFeatureCaseLawSearch => 'Поиск судебной практики';

  @override
  String get paymentsFeatureManualDocumentTemplates => 'Шаблоны документов';

  @override
  String get paymentsFeatureTemplateDownload => 'Скачивание шаблонов';

  @override
  String get paymentsFeatureManualDocumentFill =>
      'Заполнение документа с адвокатом';

  @override
  String get paymentsFeatureManualDocuments =>
      'Документы, подготовленные вручную';

  @override
  String get paymentsHistoryTitle => 'История платежей';

  @override
  String get paymentsHistoryEmpty => 'Нет истории платежей';

  @override
  String get paymentsHistoryEmptyText => 'Ваши счета появятся здесь.';

  @override
  String get paymentsStatusPaid => 'Оплачено';

  @override
  String get paymentsStatusPending => 'Ожидает';

  @override
  String get paymentsStatusFailed => 'Ошибка';

  @override
  String get paymentsStatusCancelled => 'Отменён';

  @override
  String get paymentsStatusRefunded => 'Возвращён';

  @override
  String get paymentsStatusPartiallyRefunded => 'Частично возвращён';

  @override
  String get paymentsStatusLapsed => 'Срок истёк';

  @override
  String get paymentsCheckoutTitle => 'Проверьте перед оплатой';

  @override
  String get paymentsTermsPlan => 'Тариф';

  @override
  String get paymentsTermsPeriod => 'Срок';

  @override
  String get paymentsPeriodMonthly => 'Месяц';

  @override
  String get paymentsPeriodSixMonth => '6 месяцев';

  @override
  String get paymentsPeriodYearly => 'Год';

  @override
  String get paymentsPeriodPrepaidYearly => 'Год (предоплата)';

  @override
  String get paymentsPayNow => 'К оплате сейчас';

  @override
  String get paymentsNoFees =>
      'Это полная сумма: Tezkor Himoya не добавляет к ней никаких сборов и комиссий.';

  @override
  String paymentsPromoRenew(String amount) {
    return 'Цена по акции действует только в первый период. Следующие периоды: $amount.';
  }

  @override
  String get paymentsRenewLabel => 'Продлевать автоматически';

  @override
  String paymentsEvery(int months) {
    String _temp0 = intl.Intl.pluralLogic(
      months,
      locale: localeName,
      other: 'каждые $months месяцев',
      many: 'каждые $months месяцев',
      few: 'каждые $months месяца',
      one: 'каждый месяц',
    );
    return '$_temp0';
  }

  @override
  String paymentsRenewOnText(String every, String amount) {
    return 'Тариф продлевается автоматически $every за $amount, пока вы это не отключите. Отключить можно одной кнопкой в «Мой тариф». Оплаченный период сохранится.';
  }

  @override
  String paymentsRenewOffText(int months) {
    String _temp0 = intl.Intl.pluralLogic(
      months,
      locale: localeName,
      other: '$months месяцев',
      many: '$months месяцев',
      few: '$months месяца',
      one: '$months месяц',
    );
    return 'Без автопродления: тариф закончится через $_temp0, больше списаний не будет.';
  }

  @override
  String get paymentsReadFirst => 'Перед оплатой прочитайте:';

  @override
  String get paymentsRefundRules => 'Правила оплаты и возврата';

  @override
  String get paymentsTermsOfUse => 'Условия использования';

  @override
  String paymentsPay(String amount) {
    return 'Оплатить $amount';
  }

  @override
  String get paymentsFreePlan => 'Этот тариф бесплатный.';

  @override
  String get paymentsInvoiceTitle => 'Платёж создан';

  @override
  String get paymentsInvoiceAmount => 'Сумма платежа';

  @override
  String get paymentsInvoiceStatus => 'Статус';

  @override
  String get paymentsWaitingTitle => 'Подтверждаем оплату…';

  @override
  String get paymentsWaitingText =>
      'Тариф активируется, как только провайдер подтвердит платёж. Обычно это несколько секунд.';

  @override
  String get paymentsPaidTitle => 'Оплата подтверждена';

  @override
  String get paymentsPaidText =>
      'Тариф подключён. Пользоваться им можно уже сейчас.';

  @override
  String get paymentsFailedTitle => 'Оплата не прошла';

  @override
  String get paymentsFailedText =>
      'Деньги не списаны. Попробуйте оплатить другой картой.';

  @override
  String get paymentsGoneTitle => 'Платёж не найден';

  @override
  String get paymentsGoneText =>
      'Этого платежа больше нет. Попробуйте ещё раз со страницы тарифов.';

  @override
  String get paymentsBackToPlans => 'Вернуться к тарифам';

  @override
  String get paymentsTgPeriodRefused =>
      'Этот тариф не продаётся на выбранный срок. Выберите один из доступных сроков.';

  @override
  String get paymentsMethodTitle => 'Способ оплаты';

  @override
  String get paymentsMethodOnline => 'Страница оплаты откроется в браузере';

  @override
  String get paymentsFamilyLabel => 'Тип тарифа';

  @override
  String get paymentsFamilyPersonal => 'Личный адвокат';

  @override
  String get paymentsFamilyAi => 'TH AI';

  @override
  String get paymentsShowcaseLabel => 'Возможности тарифа';

  @override
  String paymentsShowcasePage(int index, int count) {
    return '$index из $count';
  }

  @override
  String get paymentsCapSosTitle => 'Срочная помощь одной кнопкой';

  @override
  String get paymentsCapSosText =>
      'При задержании, вызове в полицию или обыске вы сразу связываетесь с дежурным адвокатом.';

  @override
  String get paymentsCapConsultTitle => 'Консультации адвоката без ограничений';

  @override
  String get paymentsCapConsultText =>
      '30-минутных консультаций по новым вопросам сколько угодно.';

  @override
  String get paymentsCapReviewTitle => 'Адвокат проверит ваш документ';

  @override
  String get paymentsCapReviewText =>
      'Договоры и важные документы: в Standard до 10 страниц, в Premium до 25.';

  @override
  String get paymentsCapTemplatesTitle => '200+ готовых шаблонов документов';

  @override
  String get paymentsCapTemplatesText =>
      'Заполняйте и скачивайте заявления, договоры и иски.';

  @override
  String get paymentsCapFamilyTitle => 'Ваша семья тоже под защитой';

  @override
  String get paymentsCapFamilyText =>
      'В Standard под защитой супруг или супруга, в Premium ещё родители и дети на иждивении.';

  @override
  String get paymentsCapAiTitle => 'TH AI ответит в любое время';

  @override
  String get paymentsCapAiText =>
      'Опишите ситуацию простыми словами. Ответ опирается на законы Узбекистана.';

  @override
  String get paymentsCapAiAnswerTitle => 'Ответ со статьями закона';

  @override
  String get paymentsCapAiAnswerText =>
      'В ответах указываются нужные статьи и источники.';

  @override
  String get paymentsCapAiTemplatesTitle =>
      'Premium: шаблоны и экспорт в PDF/DOCX';

  @override
  String get paymentsCapAiTemplatesText =>
      'Заполняйте готовые шаблоны документов и скачивайте файл.';

  @override
  String paymentsIncludesTitle(String plan) {
    return 'Что входит в тариф $plan';
  }

  @override
  String get paymentsManage => 'Управление тарифом';

  @override
  String paymentsNextCharge(String date) {
    return 'Следующий платёж · $date';
  }

  @override
  String paymentsActiveUntil(String date) {
    return 'Активен до $date';
  }

  @override
  String get paymentsFreeNoPay => 'Оплата не требуется';

  @override
  String paymentsCurrentPlanLine(String plan) {
    return 'Ваш тариф: $plan';
  }

  @override
  String paymentsContractVersion(int n) {
    return 'Версия $n';
  }

  @override
  String get paymentsContractFixed =>
      'Условия зафиксированы на текущий период: даже если тариф потом изменится, до продления они не меняются.';

  @override
  String get paymentsContractChangedTitle => 'Условия тарифа изменились';

  @override
  String get paymentsContractChangedText =>
      'Со следующей оплаты действуют новые условия. Чтобы продолжить, подтвердите согласие с ними.';

  @override
  String get paymentsContractNextTerms => 'Новые условия';

  @override
  String paymentsContractNextVersion(int n) {
    return 'Новые условия (версия $n)';
  }

  @override
  String paymentsContractPriceOf(String period) {
    return 'Цена · $period';
  }

  @override
  String get paymentsContractPrice => 'Цена';

  @override
  String get paymentsContractConsent => 'Согласен с новыми условиями';

  @override
  String get paymentsContractConsentDone =>
      'Спасибо! Новые условия начнут действовать со следующего периода.';

  @override
  String get paymentsContractConsentFailed =>
      'Не удалось отправить согласие. Попробуйте ещё раз.';

  @override
  String get paymentsContractStop => 'Не продлевать';

  @override
  String get paymentsContractStopDone =>
      'Автопродление выключено: подписка работает на прежних условиях до конца текущего периода.';

  @override
  String get paymentsContractStopFailed =>
      'Не удалось изменить. Попробуйте ещё раз.';

  @override
  String get paymentsContractAgreed =>
      'Вы согласились с новыми условиями. Они начнут действовать со следующего продления.';

  @override
  String paymentsContractAgreedOn(String date) {
    return 'Вы согласились с новыми условиями $date. Они начнут действовать со следующего продления.';
  }

  @override
  String get paymentsContractTermUnavailable => 'Недоступно';

  @override
  String get paymentsContractTermUnlimited => 'Без лимита';

  @override
  String get paymentsContractTermLimited => 'С лимитом';

  @override
  String paymentsContractTermLimitedN(String period, int n) {
    return '$n $period';
  }

  @override
  String get paymentsContractPerDay => 'в день';

  @override
  String get paymentsContractPerWeek => 'в неделю';

  @override
  String get paymentsContractPerMonth => 'в месяц';

  @override
  String get paymentsContractPerBilling => 'за оплаченный период';

  @override
  String get paymentsContractPerYear => 'в год';

  @override
  String get paymentsContractPer30Days => 'за 30 дней';

  @override
  String get paymentsContractPerOther => 'за период';

  @override
  String get paymentsAutopayTitle => 'Автоплатёж';

  @override
  String get paymentsAutopaySub =>
      'Оплата тарифа каждый месяц списывается с привязанной карты. Так тариф не прервётся.';

  @override
  String get paymentsAutopayCurrent => 'Текущий тариф';

  @override
  String get paymentsAutopayNone => 'Нет активного тарифа';

  @override
  String get paymentsAutopayNoneHint => 'Сейчас тариф не подключён.';

  @override
  String get paymentsAutopayNext => 'Дата следующего списания';

  @override
  String get paymentsAutopayNextEmpty => 'Появится после подключения тарифа.';

  @override
  String get paymentsAutopayCard => 'Привязанная карта';

  @override
  String get paymentsAutopayNoCard => 'Карта не привязана';

  @override
  String get paymentsAutopayNoCardHint => 'Добавьте карту для оплаты.';

  @override
  String get paymentsAutopayToggle => 'Списывать каждый месяц';

  @override
  String get paymentsAutopayOn => 'Включён';

  @override
  String get paymentsAutopayOff => 'Выключен';

  @override
  String get paymentsAutopayNoSubscription =>
      'Автоплатёж включается на странице оплаты при выборе тарифа.';

  @override
  String get paymentsAutopayBind => 'Привязать карту';

  @override
  String get paymentsAutopaySafe =>
      'Здесь деньги не списываются, сохраняется только настройка. Полный номер карты не хранится.';

  @override
  String get paymentsAutopaySaved => 'Настройка сохранена.';

  @override
  String get paymentsAutopaySaveError => 'Не удалось сохранить настройку.';

  @override
  String get paymentsAutopayCardsError => 'Не удалось загрузить карты.';

  @override
  String get paymentsBindTitle => 'Привязать карту';

  @override
  String get paymentsBindNote =>
      'Карта сохраняется в профиле: только тип, последние 4 цифры и срок. Полный номер и CVV не запрашиваются, деньги не списываются.';

  @override
  String get paymentsBindBrand => 'Тип карты';

  @override
  String get paymentsBindLast4 => 'Последние 4 цифры';

  @override
  String get paymentsBindLast4Invalid => 'Введите последние 4 цифры карты';

  @override
  String get paymentsBindExpires => 'Срок действия (необязательно)';

  @override
  String get paymentsBindExpiresFormat => 'Укажите срок в формате ММ/ГГ';

  @override
  String get paymentsBindExpiresPast => 'Срок действия карты истёк';

  @override
  String get paymentsBindSave => 'Сохранить';

  @override
  String get paymentsBindSaved => 'Карта привязана';

  @override
  String get paymentsBindFailed =>
      'Не удалось сохранить карту. Попробуйте ещё раз.';

  @override
  String get paymentsBindLast4Hint => 'Последние 4 цифры вашей карты';

  @override
  String get paymentsActivatedTitle => 'Тариф подключён';

  @override
  String get paymentsActivatedText =>
      'Оплата не понадобилась. Возможностями тарифа можно пользоваться уже сейчас.';

  @override
  String get paymentsInvoiceMissing =>
      'Платёж не создан. Попробуйте ещё раз или напишите в поддержку.';

  @override
  String paymentsProviderOff(String name) {
    return 'Оплата через $name сейчас не работает.';
  }

  @override
  String get paymentsProviderOffAny => 'Платёжная система сейчас не работает.';

  @override
  String get paymentsProviderOffOther => 'Можно оплатить другим способом.';

  @override
  String get paymentsProviderOffHelp =>
      'Попробуйте чуть позже или напишите в поддержку.';

  @override
  String paymentsPayVia(String name) {
    return 'Оплатить через $name';
  }

  @override
  String get paymentsFamilyCovered =>
      'Вы подключены к этому тарифу как член семьи. Тарифом управляет его владелец.';

  @override
  String paymentsFamilyCoveredUntil(String date) {
    return 'Тариф действует до $date.';
  }

  @override
  String get paymentsFeatureSosMinutes => 'Минуты срочной помощи';

  @override
  String paymentsMinutesUsage(int used, int limit) {
    return 'Использовано $used из $limit мин';
  }

  @override
  String get profileTitle => 'Профиль';

  @override
  String get profilePhotoUpdated => 'Фото профиля обновлено.';

  @override
  String get profileMyId => 'Мой ID';

  @override
  String get profileEmailMissing => 'Email не указан';

  @override
  String get profileNotSet => 'Не указано';

  @override
  String get profileLoadError => 'Не удалось загрузить профиль';

  @override
  String get profileMenuPersonal => 'Личные данные';

  @override
  String get profileMenuLanguage => 'Язык и тема';

  @override
  String get profileMenuOtpChannel => 'Коды подтверждения';

  @override
  String get profileMenuSessions => 'Активные устройства';

  @override
  String get profileMenuNotifications => 'Настройки уведомлений';

  @override
  String get profileMenuLegal => 'Правовые документы';

  @override
  String get profileMenuPlans => 'Тарифы';

  @override
  String get profileMenuOrders => 'Мои заказы услуг';

  @override
  String get profileMenuDocumentRequests => 'Мои юридические документы';

  @override
  String get profileMenuUrgentRequests => 'Мои заявки на срочного адвоката';

  @override
  String get profileMenuFamily => 'Члены семьи';

  @override
  String get profileMenuCards => 'Способы оплаты';

  @override
  String get profileMenuReferrals => 'Пригласить друга';

  @override
  String get profileMenuReviews => 'Оценки и отзывы';

  @override
  String get profileTfaOff => 'Выключена';

  @override
  String get profileSignOut => 'Выйти';

  @override
  String get profileSignOutTitle => 'Выйти из аккаунта?';

  @override
  String get profileSignOutText =>
      'Чтобы войти снова, понадобятся номер телефона и пароль.';

  @override
  String get profileStatusExpired => 'Истекло';

  @override
  String get profileDataDownloadTitle => 'Скачать мои данные';

  @override
  String get profileEditTitle => 'Изменить профиль';

  @override
  String get profileName => 'Имя';

  @override
  String get profileNamePh => 'Ваше имя';

  @override
  String get profileEmail => 'Email';

  @override
  String get profileEmailPh => 'you@email.com';

  @override
  String get profilePhone => 'Телефон';

  @override
  String get profilePhotoHint => 'JPG или PNG, до 512×512';

  @override
  String get profilePhotoRemove => 'Удалить фото';

  @override
  String get profilePhotoFailed =>
      'Не удалось прочитать фото. Выберите другое.';

  @override
  String get profileNameShort => 'Введите не менее 2 букв';

  @override
  String get profileEmailInvalid => 'Неверный email, например: name@mail.uz';

  @override
  String get profileSaved => 'Сохранено.';

  @override
  String get profileSaveFailed => 'Не удалось сохранить';

  @override
  String get profileRemoveFailed => 'Не удалось удалить';

  @override
  String get profileLanguageSection => 'Язык приложения';

  @override
  String get profileThemeSection => 'Тема';

  @override
  String get profileThemeSystem => 'Как на устройстве';

  @override
  String get profileThemeLight => 'Светлая';

  @override
  String get profileThemeDark => 'Тёмная';

  @override
  String get profileTfaTitle => 'Двухфакторная защита (2FA)';

  @override
  String get profileTfaDesc =>
      'При каждом входе код приходит выбранным способом: Telegram-бот, SMS, Telegram Verification Codes или приложение-аутентификатор. Так аккаунт защищён надёжнее.';

  @override
  String get profileTfaEnabledBadge => 'Включена';

  @override
  String get profileTfaCurrentMethod => 'Текущий способ';

  @override
  String get profileTfaMethodTotp => 'Приложение-аутентификатор';

  @override
  String get profileTfaMethodTotpText =>
      'Код обновляется каждые 30 секунд в приложении Authenticator (Google/Microsoft Authenticator).';

  @override
  String get profileTfaMethodCode => 'Одноразовый код';

  @override
  String get profileTfaMethodCodeText =>
      'При каждом входе 6-значный код приходит способом, выбранным в разделе «Коды подтверждения».';

  @override
  String get profileTfaMandatory =>
      'Для вашей роли двухфакторная защита обязательна. Отключить её нельзя.';

  @override
  String get profileTfaMandatoryEnable =>
      'Для вашей роли двухфакторная защита обязательна. Включите её сейчас: через приложение-аутентификатор или одноразовый код.';

  @override
  String get profileTfaSwitchToTotp => 'Перейти на приложение-аутентификатор';

  @override
  String get profileTfaDisable => 'Отключить';

  @override
  String get profileTfaDisableTitle => 'Отключить 2FA?';

  @override
  String get profileTfaDisableText =>
      'При входе будет запрашиваться только пароль.';

  @override
  String get profileTfaEnabled => '2FA включена.';

  @override
  String get profileTfaDisabled => '2FA отключена.';

  @override
  String get profileTfaErrStart => 'Не удалось выполнить. Попробуйте снова.';

  @override
  String get profileTfaErrVerify =>
      'Неверный или просроченный код. Попробуйте снова.';

  @override
  String get profileTfaCodeLabel => 'Отправленный вам код';

  @override
  String get profileTfaTotpSetupTitle => 'Подключить Authenticator';

  @override
  String get profileTfaScanHint =>
      'Отсканируйте QR-код в Google Authenticator, Authy и т.п., затем введите 6-значный код.';

  @override
  String get profileTfaSecretLabel => 'Или введите ключ вручную';

  @override
  String get profileTfaTotpCodeLabel => '6-значный код из приложения';

  @override
  String get profileTfaOpenInApp => 'Открыть в приложении-аутентификаторе';

  @override
  String get profileTfaQrUnavailable =>
      'Не удалось показать QR-код. Введите ключ вручную или откройте его в приложении.';

  @override
  String get profileTfaVerify => 'Подтвердить';

  @override
  String profileOtpExpiresIn(String time) {
    return 'Код действует ещё $time';
  }

  @override
  String get profileOtpExpired => 'Срок кода истёк. Запросите новый.';

  @override
  String profileOtpBlockedFor(String time) {
    return 'Ввести код снова можно через $time.';
  }

  @override
  String get profileOtpResend => 'Отправить код повторно';

  @override
  String profileOtpResendIn(String time) {
    return 'Повторная отправка через $time';
  }

  @override
  String get profileOtpResent =>
      'Новый код отправлен. Предыдущий код больше не действует.';

  @override
  String get profileOtpResendError =>
      'Не удалось отправить код повторно. Попробуйте чуть позже.';

  @override
  String get profileOtpNewCode => 'Получить новый код';

  @override
  String get profileOtpChannelDesc =>
      'Выберите, как получать коды для входа, 2FA и важных действий. Новый способ включится только после того, как вы подтвердите код, пришедший этим способом.';

  @override
  String get profileOtpChannelCurrent => 'Текущий способ';

  @override
  String get profileOtpChannelChoose => 'Способы';

  @override
  String get profileOtpChannelCurrentBadge => 'Текущий';

  @override
  String get profileOtpChannelDefaultBadge => 'По умолчанию';

  @override
  String get profileOtpChannelPickOther =>
      'Чтобы изменить, выберите другой способ.';

  @override
  String get profileOtpChannelSend => 'Отправить код подтверждения';

  @override
  String get profileOtpChannelModalTitle => 'Подтвердите новый способ';

  @override
  String get profileOtpChannelCodeLabel => 'Код подтверждения';

  @override
  String get profileOtpChannelConfirm => 'Подтвердить';

  @override
  String get profileOtpChannelSuccessTitle => 'Способ изменён';

  @override
  String profileOtpChannelSuccess(String method) {
    return 'Теперь коды подтверждения будут приходить через «$method».';
  }

  @override
  String get profileOtpChannelIncorrect =>
      'Неверный или просроченный код. Попробуйте ещё раз.';

  @override
  String get profileOtpChannelNotFound =>
      'Этот запрос подтверждения не найден или уже использован. Запросите новый код.';

  @override
  String get profileOtpChannelInvalid =>
      'Этот способ выбрать нельзя. Выберите другой.';

  @override
  String get profileOtpChannelSessionExpired =>
      'Сессия истекла. Войдите снова.';

  @override
  String get profileOtpChannelError =>
      'Не удалось выполнить действие. Попробуйте ещё раз.';

  @override
  String get profileOtpChannelNoOther => 'Других способов пока нет.';

  @override
  String profileOtpChannelUnavailable(String method) {
    return 'Не удалось отправить код через «$method»: сервис временно недоступен. Выберите другой способ или повторите попытку чуть позже.';
  }

  @override
  String get profileOtpChannelOpenBot => 'Открыть Telegram-бот';

  @override
  String get profileOtpChannelMissing => 'Не удалось открыть эту настройку.';

  @override
  String get profileOtpMethodTelegramBot => 'Telegram-бот Tezkor Himoya';

  @override
  String get profileOtpMethodTelegramBotDesc =>
      'Код придёт от Telegram-бота Tezkor Himoya Verification Codes.';

  @override
  String get profileOtpMethodSms => 'SMS';

  @override
  String get profileOtpMethodSmsDesc =>
      'Код придёт SMS-сообщением на этот номер телефона.';

  @override
  String get profileOtpMethodGateway => 'Telegram Verification Codes';

  @override
  String get profileOtpMethodGatewayDesc =>
      'Код придёт через официальный сервис подтверждения Telegram.';

  @override
  String get profileOtpSentTelegramBot =>
      'Код отправлен в Telegram-бот Tezkor Himoya. Откройте бот и введите полученный 6-значный код.';

  @override
  String profileOtpSentSms(String phone) {
    return 'Код отправлен SMS на номер $phone.';
  }

  @override
  String profileOtpSentGateway(String phone) {
    return 'Код отправлен на номер $phone через Telegram Verification Codes.';
  }

  @override
  String get profileSessionsEmpty => 'Активных устройств нет.';

  @override
  String get profileSessionDevice => 'Устройство';

  @override
  String get profileSessionThisDevice => 'Это устройство';

  @override
  String get profileSessionRevoke => 'Выйти';

  @override
  String get profileSessionRevokeTitle =>
      'Выйти из аккаунта на этом устройстве?';

  @override
  String get profileSessionRevokeText =>
      'Все входы на этом устройстве будут закрыты.';

  @override
  String get profileSessionRevokeCurrentText =>
      'Это текущее устройство. После завершения вы выйдете из аккаунта.';

  @override
  String get profileSessionRevokeFailed =>
      'Не удалось завершить вход на устройстве';

  @override
  String get profileFamilyAdd => 'Добавить члена семьи';

  @override
  String get profileFamilyEmpty => 'Члены семьи не добавлены';

  @override
  String get profileFamilyEmptyText =>
      'Добавьте членов семьи, чтобы пользоваться тарифом вместе.';

  @override
  String get profileFamilyShareNote =>
      'Если у вас активный тариф, разрешённые члены семьи могут им пользоваться.';

  @override
  String get profileFamilyPlanRequired =>
      'Для этого сначала нужно оформить активный тариф.';

  @override
  String get profileFamilyShare => 'Разрешить';

  @override
  String get profileFamilyShared => 'Разрешено';

  @override
  String get profileFamilyShareFailed => 'Не удалось изменить доступ';

  @override
  String get profileFamilyRemoveTitle => 'Удалить члена семьи?';

  @override
  String profileFamilyRemoveText(String name) {
    return '$name будет удалён из списка и потеряет доступ к вашему тарифу.';
  }

  @override
  String get profileFamilyMemberName => 'Ф.И.О.';

  @override
  String get profileFamilyMemberPhone => 'Телефон';

  @override
  String get profileFamilyRelation => 'Отношение';

  @override
  String get profileFamilyRelationPh => 'Супруг(а), ребёнок…';

  @override
  String get profileChoosePlan => 'Выбрать тариф';

  @override
  String get profileCardsAdd => 'Добавить карту';

  @override
  String get profileCardsEmpty => 'Сохранённых карт пока нет.';

  @override
  String get profileCardsEmptyText =>
      'С сохранённой картой оплата проходит быстрее.';

  @override
  String get profileCardDefault => 'Основная';

  @override
  String get profileCardFallback => 'Карта';

  @override
  String get profileCardBrand => 'Тип карты';

  @override
  String get profileCardLast4 => 'Последние 4 цифры';

  @override
  String get profileCardLast4Invalid => 'Введите последние 4 цифры карты';

  @override
  String get profileCardExpires => 'Срок';

  @override
  String get profileCardExpiresFormat =>
      'Укажите срок в формате ММ/ГГ, например 08/28';

  @override
  String get profileCardExpiresPast => 'Срок действия этой карты истёк';

  @override
  String get profileCardRemoveTitle => 'Удалить карту?';

  @override
  String profileCardRemoveText(String card) {
    return '$card будет удалена из сохранённых карт.';
  }

  @override
  String get profileReferralsBanner => 'Пригласите друзей в Tezkor Himoya';

  @override
  String get profileReferralsSubtitle =>
      'Бонус за каждого друга. Если 5 и более друзей оформят подписку — до 5% скидки на вашу подписку.';

  @override
  String get profileReferralsCode => 'Ваш код приглашения';

  @override
  String get profileReferralsLink => 'Ссылка';

  @override
  String get profileReferralsShare => 'Поделиться';

  @override
  String get profileReferralsShareText =>
      'Надёжная юридическая помощь в Tezkor Himoya. Присоединяйтесь по моей ссылке:';

  @override
  String get profileReferralsShareCopied =>
      'Текст приглашения и ссылка скопированы. Отправьте их другу.';

  @override
  String get profileReferralsInvited => 'Приглашено';

  @override
  String get profileReferralsJoined => 'Присоединились';

  @override
  String get profileReferralsReward => 'Бонус (сум)';

  @override
  String get profileReferralsGoalTitle => 'Скидка за приглашения';

  @override
  String profileReferralsGoalMeta(int joined, int goal) {
    return 'Подписались $joined из $goal друзей';
  }

  @override
  String profileReferralsGoalOn(int percent) {
    return '$percent% активна';
  }

  @override
  String profileReferralsDiscountActive(int percent) {
    return 'Реферальная скидка $percent% активна. Она применяется к подписке автоматически.';
  }

  @override
  String profileReferralsDiscountProgress(int remaining, int percent) {
    return 'Ещё $remaining друзей с подпиской — и откроется реферальная скидка $percent%.';
  }

  @override
  String get profileReferralsHowTitle => 'Как это работает';

  @override
  String get profileReferralsHowSub => 'Три шага, и бонус получите вы оба.';

  @override
  String get profileReferralsStep1 => 'Отправьте свою ссылку друзьям.';

  @override
  String get profileReferralsStep2 =>
      'Они регистрируются и пользуются первой услугой.';

  @override
  String get profileReferralsStep3 => 'Вы оба получаете бонус.';

  @override
  String get profileReferralsInvitesTitle => 'Ваши приглашения';

  @override
  String get profileReferralsEmptyTitle => 'Приглашений пока нет';

  @override
  String get profileReferralsEmptyText =>
      'Поделитесь ссылкой. Приглашённые друзья появятся здесь.';

  @override
  String get profileReferralsStatusInvited => 'Приглашён';

  @override
  String get profileReferralsStatusJoined => 'Присоединился';

  @override
  String get profileReferralsStatusRewarded => 'Бонус начислен';

  @override
  String get profileReferralsQrHint => 'Отсканируйте или покажите другу';

  @override
  String get profileReviewsPendingTitle => 'Дела без оценки';

  @override
  String get profileReviewsPendingLead => 'Оцените завершённые дела.';

  @override
  String get profileReviewsRate => 'Оценить';

  @override
  String get profileReviewsMineTitle => 'Мои отзывы';

  @override
  String get profileReviewsEmpty =>
      'Нет дел для оценки. После завершения дела появятся здесь.';

  @override
  String get profileReviewsNoPending => 'Нет дел для оценки';

  @override
  String get profileReviewsNoMine => 'Оставленные отзывы будут здесь.';

  @override
  String get profileReviewsModalTitle => 'Оценить дело';

  @override
  String get profileReviewsRatingLabel => 'Ваша оценка';

  @override
  String get profileReviewsCommentLabel => 'Комментарий';

  @override
  String get profileReviewsCommentPh => 'Напишите о вашем опыте…';

  @override
  String get profileReviewsThanks => 'Спасибо за отзыв!';

  @override
  String get profileReviewsSendFailed => 'Не удалось отправить оценку';

  @override
  String get profileRating1 => 'Очень плохо';

  @override
  String get profileRating2 => 'Плохо';

  @override
  String get profileRating3 => 'Средне';

  @override
  String get profileRating4 => 'Хорошо';

  @override
  String get profileRating5 => 'Отлично';

  @override
  String profileRatingStar(int n) {
    return '$n из 5';
  }

  @override
  String profileAppVersion(String version) {
    return 'Версия $version';
  }

  @override
  String get profilePlanCurrent => 'Текущий тариф';

  @override
  String profilePlanUntil(String date) {
    return 'до $date';
  }

  @override
  String get profilePhotoChange => 'Изменить фото';

  @override
  String get profilePhotoAdd => 'Добавить фото';

  @override
  String get profilePhoneHint =>
      'Номер телефона привязан к аккаунту. Его нельзя изменить.';

  @override
  String get profileCardsSafeNote =>
      'Сохраняются только тип карты, последние 4 цифры и срок действия. Полный номер и CVV никогда не запрашиваются.';

  @override
  String get profileSessionsHint =>
      'Если видите незнакомое устройство, сразу завершите его сессию.';

  @override
  String get profileTfaChooseMethod => 'Выберите способ';

  @override
  String get profileTfaRecommended => 'Рекомендуем';

  @override
  String get profileSecuritySignIn => 'Вход и устройства';

  @override
  String get profileSecurityLogs => 'История аккаунта';

  @override
  String get profileSecurityEventsTitle => 'История входов';

  @override
  String get profileSecurityEventsMenuHint =>
      'Когда и с какого устройства был вход';

  @override
  String get profileSecurityEventsLead =>
      'Здесь видно, когда и с какого устройства входили в аккаунт.';

  @override
  String get profileSecurityEventsEmpty => 'Входов пока нет';

  @override
  String get profileLogPrivate => 'Эти данные видите только вы.';

  @override
  String get profileActivityTitle => 'Активность аккаунта';

  @override
  String get profileActivityMenuHint =>
      'Входы, заказы, документы и изменения профиля';

  @override
  String get profileActivityLead =>
      'Входы, заказы, документы и изменения профиля записываются здесь.';

  @override
  String get profileActivityEmptyTitle => 'Действий пока нет';

  @override
  String get profileActivityEmptyText =>
      'Входы, заказы, документы и изменения профиля записываются здесь.';

  @override
  String get profileActivitySearchHint => 'Поиск по журналу';

  @override
  String get profileActivityClear => 'Очистить поиск';

  @override
  String get profileActivityNoMatch => 'Подходящих записей нет';

  @override
  String get profileActivityNoMatchText =>
      'Измените фильтр или очистите поиск.';

  @override
  String profileActivityMore(int shown, int total) {
    return 'Показаны последние $shown из $total записей. Уточните поиском или фильтром.';
  }

  @override
  String get profileActivityGroupAll => 'Все';

  @override
  String get profileActivityGroupAuth => 'Вход';

  @override
  String get profileActivityGroupOrders => 'Заказы';

  @override
  String get profileActivityGroupDocuments => 'Документы';

  @override
  String get profileActivityGroupProfile => 'Профиль';

  @override
  String get profileActivityGroupOther => 'Другое';

  @override
  String get profileLogLogin => 'Вход';

  @override
  String get profileLogLogout => 'Выход';

  @override
  String get profileLogPayment => 'Платёж';

  @override
  String get profileLogSubscription => 'Подписка';

  @override
  String get profileLogGift => 'Подарок';

  @override
  String get profileLogDocument => 'Документ';

  @override
  String get profileLogChat => 'Чат';

  @override
  String get profileLogSuspiciousLogin => 'Подозрительный вход (смена IP)';

  @override
  String get profileLogPasswordChanged => 'Пароль изменён';

  @override
  String get profileLogTwoFactorEnabled => '2FA включена';

  @override
  String get profileLogTwoFactorDisabled => '2FA отключена';

  @override
  String get profileLogNewDeviceLogin => 'Вход с нового устройства';

  @override
  String get profileLogNewIpLogin => 'Вход с нового IP-адреса';

  @override
  String get profileLogFailedLogin => 'Неудачная попытка входа';

  @override
  String get profileLogOtpFailed => 'Введён неверный код';

  @override
  String get profileLogSessionRevoked => 'Сеанс завершён';

  @override
  String get profileLogPasswordReset => 'Пароль восстановлен';

  @override
  String get profileLogTelegramLinked => 'Telegram подключён';

  @override
  String get profileLogOtpDeliveryChanged => 'Изменён способ получения кодов';

  @override
  String get profileReferralsSellerTitle => 'Пригласить коллег';

  @override
  String get profileReferralsSellerBanner =>
      'Пригласите коллег в Tezkor Himoya';

  @override
  String get profileReferralsSellerSubtitle =>
      'Чем больше приглашённых вами адвокатов и юристов активно работают, тем ниже ваша комиссия платформы: с 18% до 13%.';

  @override
  String get profileReferralsSellerShareText =>
      'Tezkor Himoya помогает адвокатам и юристам вести клиентов, заказы и оплату в одном месте. Присоединяйтесь по моей ссылке:';

  @override
  String get profileReferralsCommissionTitle => 'Лестница комиссии';

  @override
  String profileReferralsCommissionNow(int pct) {
    return 'Текущая комиссия: $pct%';
  }

  @override
  String profileReferralsCommissionProgress(
    int joined,
    int remaining,
    int pct,
  ) {
    return 'Присоединились коллеги: $joined. Ещё $remaining, и комиссия станет $pct%.';
  }

  @override
  String profileReferralsCommissionMax(int pct) {
    return 'Открыта самая низкая комиссия: $pct%.';
  }

  @override
  String get profileReferralsCommissionStart => 'Базовая';

  @override
  String profileReferralsCommissionAt(int n) {
    return '$n активных коллег';
  }

  @override
  String get profileReferralsCommissionNote =>
      'Комиссию рассчитывает и применяет платформа. Здесь показан только прогресс.';

  @override
  String get profileReferralsInvitedColleagues => 'Приглашено';

  @override
  String get profileReferralsJoinedColleagues => 'Присоединились';

  @override
  String get profileReferralsRewardRow => 'Вознаграждение';

  @override
  String get profileReferralsSellerHowSub =>
      'Три шага: коллеги присоединяются, ваша комиссия снижается.';

  @override
  String get profileReferralsSellerStep1 =>
      'Отправьте ссылку коллегам — адвокатам и юристам.';

  @override
  String get profileReferralsSellerStep2 =>
      'Они регистрируются, проходят проверку и начинают работать.';

  @override
  String get profileReferralsSellerStep3 =>
      'Чем больше активных коллег, тем ниже ваша комиссия.';

  @override
  String get profileReferralsSellerEmptyText =>
      'Поделитесь ссылкой. Приглашённые коллеги появятся здесь.';

  @override
  String get profileDataDeleteButton => 'Удалить аккаунт';

  @override
  String get profileDataDeleteText =>
      'Посмотрите, что удаляется и что сохраняется, и отправьте запрос.';

  @override
  String get profilePromoTitle => 'Личный адвокат 24/7';

  @override
  String get profilePromoText =>
      'Дежурный адвокат, SOS и проверка документов в одной подписке.';

  @override
  String get profilePromoAction => 'Выбрать';

  @override
  String profileSessionLastActive(String time) {
    return 'Последняя активность: $time';
  }

  @override
  String profileLogChanges(int count) {
    return 'Изменения · $count';
  }

  @override
  String get profileLogBefore => 'Было';

  @override
  String get profileLogAfter => 'Стало';

  @override
  String get profileLogEmptyValue => 'пусто';

  @override
  String get profileLogYes => 'Да';

  @override
  String get profileLogNo => 'Нет';

  @override
  String get profileLogMethodPassword => 'По паролю';

  @override
  String get profileLogMethodCode => 'По коду';

  @override
  String get profileLogMethodTwoFactor => 'Двухэтапная проверка';

  @override
  String get profileLogMethodTelegram => 'Через Telegram';

  @override
  String get profilePanelEdit => 'Изменить';

  @override
  String get profilePanelShare => 'Поделиться';

  @override
  String get profilePanelSettings => 'Настройки';

  @override
  String profilePanelShareText(String url) {
    return 'Мой профиль в Tezkor Himoya: $url';
  }

  @override
  String get recordingsTitle => 'Записи встреч';

  @override
  String get recordingsMenu => 'Записи встреч';

  @override
  String get recordingsEmptyTitle => 'Записей пока нет';

  @override
  String get recordingsEmptyText =>
      'Во время звонка нажмите кнопку записи вверху.';

  @override
  String get recordingsRecovered => 'Восстановлена';

  @override
  String get recordingsRecoveredHint =>
      'Приложение закрылось во время записи. Последних секунд может не быть.';

  @override
  String recordingsConsentBy(String names) {
    return 'Согласие: $names';
  }

  @override
  String recordingsAllowedBy(String names) {
    return 'Разрешение: $names';
  }

  @override
  String recordingsNotified(String names) {
    return 'Уведомлены: $names';
  }

  @override
  String get recordingsPlay => 'Прослушать';

  @override
  String get recordingsShare => 'Поделиться';

  @override
  String get recordingsDelete => 'Удалить';

  @override
  String get recordingsDeleteTitle => 'Удалить запись?';

  @override
  String get recordingsDeleteLead =>
      'Она будет удалена без возможности восстановления.';

  @override
  String get recordingsDeleteFailed =>
      'Не удалось удалить. Попробуйте ещё раз.';

  @override
  String get recordingsDeleted => 'Запись удалена';

  @override
  String get recordingsNoApp =>
      'Нет приложения для этого файла. Откройте его через «Поделиться».';

  @override
  String get recordingsMissing => 'Файл записи не найден';

  @override
  String get recordingsShareFailed => 'Не удалось поделиться';

  @override
  String recordingsTotal(int count, String size) {
    return 'Всего: $count · $size';
  }

  @override
  String get recordingsUntitled => 'Встреча';

  @override
  String get recordingsToday => 'Сегодня';

  @override
  String get recordingsYesterday => 'Вчера';

  @override
  String get recordingsToFiles => 'Загрузить в «Мои файлы»';

  @override
  String get recordingsToFilesHint =>
      'Положите в папку клиента, там можно расшифровать';

  @override
  String get recordingsPlayerArtist => 'Tezkor Himoya · запись встречи';

  @override
  String get recordingsPlayerBack => 'Назад на 15 секунд';

  @override
  String get recordingsPlayerForward => 'Вперёд на 15 секунд';

  @override
  String get recordingsPlayerPause => 'Пауза';

  @override
  String recordingsPlayerRate(String rate) {
    return 'Скорость: $rate';
  }

  @override
  String get recordingsPlayerLockHint =>
      'Запись играет и на заблокированном телефоне. Управление — на экране блокировки.';

  @override
  String get recordingsPlayerFailed => 'Не удалось открыть запись.';

  @override
  String get recordingsUploading => 'Отправляется в Tezkor Himoya';

  @override
  String get recordingsUploaded =>
      'Отправлено в Tezkor Himoya. Текст будет подготовлен.';

  @override
  String get recordingsUploadFailed => 'Не отправлено';

  @override
  String get recordingsUploadTooLarge =>
      'Запись слишком большая, отправить не удалось';

  @override
  String get recordingsTranscript => 'Посмотреть текст';

  @override
  String get recordingsUploadedClient => 'Отправлено адвокату';

  @override
  String get recordingsUploadTooLong =>
      'Запись длиннее 4 часов, отправить не удалось';

  @override
  String get recordingsRejectedConsent => 'Нет согласия, отправить не удалось';

  @override
  String get recordingsRejectedForbidden => 'Нет права отправлять эту запись';

  @override
  String get recordingsRejectedFile => 'Файл не принят';

  @override
  String get recordingsRejected => 'Запись не принята';

  @override
  String get recordingsOpenInFiles => 'Открыть в «Моих файлах»';

  @override
  String get recordingsDeleteLeadSent =>
      'Она будет удалена с телефона. Копия и текст в «Моих файлах» останутся.';

  @override
  String get recordingsDeleteLeadSentClient =>
      'Она будет удалена с телефона. Копия, отправленная адвокату, останется.';

  @override
  String get regionsTashkent => 'Город Ташкент';

  @override
  String get regionsAndijan => 'Андижанская область';

  @override
  String get regionsBukhara => 'Бухарская область';

  @override
  String get regionsFergana => 'Ферганская область';

  @override
  String get regionsJizzakh => 'Джизакская область';

  @override
  String get regionsNamangan => 'Наманганская область';

  @override
  String get regionsNavoi => 'Навоийская область';

  @override
  String get regionsKashkadarya => 'Кашкадарьинская область';

  @override
  String get regionsKarakalpakstan => 'Республика Каракалпакстан';

  @override
  String get regionsSamarkand => 'Самаркандская область';

  @override
  String get regionsSyrdarya => 'Сырдарьинская область';

  @override
  String get regionsSurkhandarya => 'Сурхандарьинская область';

  @override
  String get regionsTashkentRegion => 'Ташкентская область';

  @override
  String get regionsKhorezm => 'Хорезмская область';

  @override
  String get regionsShortTashkent => 'город Ташкент';

  @override
  String get regionsShortAndijan => 'Андижан';

  @override
  String get regionsShortBukhara => 'Бухара';

  @override
  String get regionsShortFergana => 'Фергана';

  @override
  String get regionsShortJizzakh => 'Джизак';

  @override
  String get regionsShortNamangan => 'Наманган';

  @override
  String get regionsShortNavoi => 'Навои';

  @override
  String get regionsShortKashkadarya => 'Кашкадарья';

  @override
  String get regionsShortKarakalpakstan => 'Республика Каракалпакстан';

  @override
  String get regionsShortSamarkand => 'Самарканд';

  @override
  String get regionsShortSyrdarya => 'Сырдарья';

  @override
  String get regionsShortSurkhandarya => 'Сурхандарья';

  @override
  String get regionsShortTashkentRegion => 'Ташкентская область';

  @override
  String get regionsShortKhorezm => 'Хорезм';

  @override
  String get scannerTooltip => 'Сканировать документ';

  @override
  String get scannerCameraTitle => 'Нет доступа к камере';

  @override
  String get scannerCameraLead =>
      'Чтобы сканировать документы, разрешите Tezkor Himoya доступ к камере в настройках телефона.';

  @override
  String get scannerCameraShort =>
      'Нет доступа к камере. Разрешите его в настройках телефона';

  @override
  String get scannerOpenSettings => 'Открыть настройки';

  @override
  String get scannerCameraRestricted =>
      'Камера на этом телефоне ограничена, поэтому сканировать нельзя';

  @override
  String get scannerUnavailable => 'На этом телефоне нет сканера документов';

  @override
  String get scannerNetwork =>
      'При первом запуске сканер загружается. Включите интернет и попробуйте снова';

  @override
  String get scannerFailed => 'Не удалось открыть сканер. Попробуйте снова.';

  @override
  String get scannerWriteFailed =>
      'Не удалось сохранить страницы. Проверьте свободное место на телефоне и попробуйте снова.';

  @override
  String get scannerImportFailed => 'Не удалось открыть фото';

  @override
  String scannerDropped(int max) {
    return 'В один документ можно добавить не больше $max страниц. Остальные не добавлены';
  }

  @override
  String get scannerReviewTitle => 'Новый скан';

  @override
  String scannerPages(int count) {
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
  String get scannerNameLabel => 'Название документа';

  @override
  String scannerDefaultName(String date) {
    return 'Скан $date';
  }

  @override
  String get scannerAddPage => 'Добавить страницу';

  @override
  String get scannerAddCamera => 'Сканировать камерой';

  @override
  String get scannerAddCameraHint => 'Края найдутся и выровняются сами';

  @override
  String get scannerAddGallery => 'Из галереи';

  @override
  String get scannerAddGalleryHint => 'Документ на фото обрежется сам';

  @override
  String scannerLimit(int max) {
    return 'Не больше $max страниц в одном документе';
  }

  @override
  String get scannerWriting => 'Готовим страницы';

  @override
  String get scannerSavePdf => 'Сохранить PDF';

  @override
  String get scannerShare => 'Поделиться';

  @override
  String get scannerView => 'Просмотр';

  @override
  String get scannerSaved => 'Скан сохранён';

  @override
  String get scannerSavedAction => 'Мои сканы';

  @override
  String get scannerSaveFailed =>
      'Не удалось сохранить. Проверьте свободное место на телефоне и попробуйте снова.';

  @override
  String get scannerBuildFailed =>
      'Не удалось подготовить PDF. Попробуйте снова.';

  @override
  String scannerPageTitle(int n) {
    return 'Страница $n';
  }

  @override
  String scannerPageCounter(int page, int total) {
    return '$page / $total';
  }

  @override
  String get scannerPageRotate => 'Повернуть';

  @override
  String get scannerPageDelete => 'Удалить';

  @override
  String get scannerPageMoveEarlier => 'Переместить раньше';

  @override
  String get scannerPageMoveLater => 'Переместить позже';

  @override
  String get scannerPageActions => 'Действия со страницей';

  @override
  String scannerPageDeleted(int n) {
    return 'Страница $n удалена';
  }

  @override
  String get scannerUndo => 'Вернуть';

  @override
  String get scannerDiscardTitle => 'Не сохранять скан?';

  @override
  String get scannerDiscardLead =>
      'Отсканированные страницы будут удалены без возможности восстановления.';

  @override
  String get scannerDiscard => 'Выйти без сохранения';

  @override
  String get scannerKeep => 'Остаться';

  @override
  String get scannerEmptyReviewTitle => 'Страниц не осталось';

  @override
  String get scannerEmptyReviewText => 'Добавьте страницу или выйдите.';

  @override
  String get scannerListTitle => 'Мои сканы';

  @override
  String get scannerMenu => 'Мои сканы';

  @override
  String get scannerEmptyTitle => 'Сканов пока нет';

  @override
  String get scannerEmptyText =>
      'Отсканируйте документ камерой. Края выровняются сами, и получится PDF.';

  @override
  String get scannerEmptyNoScanner =>
      'На этом телефоне нет сканера документов. Сохранённые сканы появятся здесь.';

  @override
  String get scannerNew => 'Сканировать документ';

  @override
  String get scannerRename => 'Изменить название';

  @override
  String get scannerRenameTitle => 'Название скана';

  @override
  String get scannerRenameEmpty => 'Введите название';

  @override
  String get scannerRenameFailed =>
      'Не удалось переименовать. Попробуйте снова.';

  @override
  String get scannerDeleteTitle => 'Удалить скан';

  @override
  String get scannerDeleteLead =>
      'Он будет полностью удалён без возможности восстановления.';

  @override
  String get scannerDeleted => 'Скан удалён';

  @override
  String get scannerDeleteFailed => 'Не удалось удалить. Попробуйте снова.';

  @override
  String get scannerMissing => 'Файл скана не найден';

  @override
  String get scannerOpenFailed => 'Не удалось открыть скан';

  @override
  String get scannerPdfSubtitle => 'Скан';

  @override
  String scannerTotal(int count, String size) {
    return 'Всего: $count · $size';
  }

  @override
  String get scannerToday => 'Сегодня';

  @override
  String get scannerYesterday => 'Вчера';

  @override
  String get scannerEditHint =>
      'Нажмите на страницу, чтобы её изменить. Чтобы поменять порядок, удерживайте и перетащите.';

  @override
  String get scannerToolCrop => 'Обрезать';

  @override
  String get scannerToolFilter => 'Фильтр';

  @override
  String get scannerToolText => 'Текст';

  @override
  String get scannerFilterOriginal => 'Оригинал';

  @override
  String get scannerFilterLighten => 'Светлее';

  @override
  String get scannerFilterAuto => 'Улучшить';

  @override
  String get scannerFilterBright => 'Магический цвет';

  @override
  String get scannerFilterEco => 'Эко';

  @override
  String get scannerFilterGray => 'Серый';

  @override
  String get scannerFilterBw => 'Ч/Б';

  @override
  String get scannerFilterAll => 'Ко всем';

  @override
  String get scannerFilterAllDone => 'Фильтр применён ко всем страницам';

  @override
  String get scannerCropTitle => 'Обрезка';

  @override
  String get scannerCropAuto => 'Авто';

  @override
  String get scannerCropFull => 'Целиком';

  @override
  String get scannerCropApply => 'Применить';

  @override
  String get scannerCropHint => 'Перетащите углы к краям документа';

  @override
  String get scannerCropInvalid =>
      'Углы стоят неправильно. Поставьте их на края документа';

  @override
  String get scannerCropArea => 'Область обрезки';

  @override
  String get scannerTextTitle => 'Текст страницы';

  @override
  String get scannerTextReading => 'Распознаём текст';

  @override
  String get scannerTextEmpty => 'На этой странице нет текста';

  @override
  String get scannerTextEmptyHint =>
      'Проверьте, что страница чёткая и не перевёрнута.';

  @override
  String get scannerTextFailed =>
      'Не удалось распознать текст. Попробуйте ещё раз.';

  @override
  String get scannerTextCopy => 'Копировать';

  @override
  String get scannerTextCopied => 'Текст скопирован';

  @override
  String get scannerTextNote =>
      'Проверьте текст. Некоторые буквы могут распознаться неверно.';

  @override
  String get scannerShareLead => 'Как отправить документ?';

  @override
  String get scannerSharePdf => 'PDF-файл';

  @override
  String scannerSharePdfHint(String size) {
    return 'Один файл · $size';
  }

  @override
  String get scannerShareImages => 'Изображения (JPG)';

  @override
  String scannerShareImagesHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count изображения',
      many: '$count изображений',
      few: '$count изображения',
      one: '$count изображение',
    );
    return '$_temp0';
  }

  @override
  String get scannerRenderFailed =>
      'Не удалось обработать страницу. Она осталась без изменений.';

  @override
  String get scannerExportFailed =>
      'Не удалось подготовить изображения. Попробуйте ещё раз.';

  @override
  String get scannerCameraModeIdCard => 'ID-карта';

  @override
  String get scannerCameraModeDocument => 'Документ';

  @override
  String get scannerCameraModeBook => 'Книга';

  @override
  String get scannerCameraModeText => 'Текст';

  @override
  String get scannerCameraHintFind => 'Наведите камеру на документ';

  @override
  String get scannerCameraHintHold => 'Не двигайте…';

  @override
  String get scannerCameraHintIdFront => 'Лицевая сторона ID-карты';

  @override
  String get scannerCameraHintIdBack => 'Теперь оборотная сторона';

  @override
  String get scannerCameraHintBook => 'Совместите середину книги с линией';

  @override
  String get scannerCameraHintText => 'Наведите камеру на текст';

  @override
  String get scannerCameraFlashOff => 'Вспышка выключена';

  @override
  String get scannerCameraFlashAuto => 'Автовспышка';

  @override
  String get scannerCameraFlashOn => 'Вспышка включена';

  @override
  String get scannerCameraHd => 'Высокое качество';

  @override
  String get scannerCameraSettings => 'Настройки камеры';

  @override
  String get scannerCameraSettingsLead => 'Настройте съёмку под себя.';

  @override
  String get scannerCameraAuto => 'Автосъёмка';

  @override
  String get scannerCameraAutoNote =>
      'Снимок делается сам, когда документ неподвижен';

  @override
  String get scannerCameraGrid => 'Сетка';

  @override
  String get scannerCameraGridNote => 'Помогает снимать документ ровно';

  @override
  String get scannerCameraShoot => 'Сделать снимок';

  @override
  String get scannerCameraGallery => 'Галерея';

  @override
  String get scannerCameraSingle => 'Один';

  @override
  String get scannerCameraBatch => 'Серия';

  @override
  String get scannerCameraDone => 'Готово';

  @override
  String scannerCameraFinish(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Снято $count страницы',
      many: 'Снято $count страниц',
      few: 'Снято $count страницы',
      one: 'Снята $count страница',
    );
    return '$_temp0. Завершить';
  }

  @override
  String get scannerCameraProcessing => 'Обрабатываем документ';

  @override
  String get scannerCameraDiscardTitle => 'Удалить снятые страницы?';

  @override
  String get scannerCameraDiscardLead =>
      'Если закрыть камеру, снятые страницы не сохранятся.';

  @override
  String get scannerCameraDiscardConfirm => 'Удалить и закрыть';

  @override
  String get scannerCameraDiscardCancel => 'Продолжить';

  @override
  String get scannerCameraTipTitle => 'Попробуйте на образце';

  @override
  String get scannerCameraTipText =>
      'Нет документа под рукой? Отсканируйте образец';

  @override
  String get scannerCameraTipSkip => 'Пропустить';

  @override
  String get scannerCameraTipNext => 'Следующий шаг';

  @override
  String get scannerCameraTipImage => 'Образец документа на столе';

  @override
  String get scannerCaptureModesTitle => 'Что сканируем?';

  @override
  String get scannerCaptureModesLead =>
      'Выберите тип. Остальное приложение сделает само.';

  @override
  String get scannerCaptureModeDocument => 'Документ';

  @override
  String get scannerCaptureModeDocumentHint => 'Одна или несколько страниц';

  @override
  String get scannerCaptureModeIdCard => 'ID-карта';

  @override
  String get scannerCaptureModeIdCardHint => 'Обе стороны на одном листе A4';

  @override
  String get scannerCaptureModeBook => 'Книга';

  @override
  String get scannerCaptureModeBookHint => 'Разворот делится на две страницы';

  @override
  String get scannerCaptureModeText => 'Текст';

  @override
  String get scannerCaptureModeTextHint =>
      'Текст с фото можно копировать и править';

  @override
  String get scannerCaptureModeIdPhoto => 'Фото на документы';

  @override
  String get scannerCaptureModeIdPhotoHint => '3×4 и другие размеры, белый фон';

  @override
  String get scannerCaptureCamera => 'Камера';

  @override
  String get scannerCaptureGallery => 'Галерея';

  @override
  String get scannerCaptureRetake => 'Переснять';

  @override
  String get scannerCaptureAgain => 'Сканировать снова';

  @override
  String get scannerCaptureEmptyTitle => 'Страницы не получены';

  @override
  String get scannerCaptureEmptyText => 'Попробуйте отсканировать ещё раз.';

  @override
  String get scannerCaptureComposeFailed =>
      'Не удалось подготовить лист. Попробуйте ещё раз.';

  @override
  String get scannerCaptureIdHeadline => 'Снимите обе стороны';

  @override
  String get scannerCaptureIdLead =>
      'Обе стороны лягут на один лист A4 в настоящем размере.';

  @override
  String get scannerCaptureIdFront => 'Лицевая сторона';

  @override
  String get scannerCaptureIdBack => 'Обратная сторона';

  @override
  String get scannerCaptureIdFrontPrompt =>
      'Положите карту лицевой стороной вверх';

  @override
  String get scannerCaptureIdBackPrompt => 'Теперь переверните карту';

  @override
  String get scannerCaptureIdBackWait => 'Сначала снимите лицевую сторону';

  @override
  String get scannerCaptureIdFrontOnly =>
      'Без обратной стороны на лист ляжет только лицевая.';

  @override
  String get scannerCaptureBookLead =>
      'Передвиньте линию на сгиб между страницами.';

  @override
  String scannerCaptureBookCounter(int index, int count) {
    return '$index / $count';
  }

  @override
  String scannerCaptureBookSpread(int n) {
    return 'Разворот $n';
  }

  @override
  String get scannerCaptureBookLeft => 'Левая страница';

  @override
  String get scannerCaptureBookRight => 'Правая страница';

  @override
  String get scannerCaptureBookCenter => 'По центру';

  @override
  String get scannerCaptureBookSplit => 'Разделить на страницы';

  @override
  String scannerCaptureBookResult(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Получится $count страницы',
      many: 'Получится $count страниц',
      few: 'Получится $count страницы',
      one: 'Получится $count страница',
    );
    return '$_temp0';
  }

  @override
  String get scannerCaptureBookLine => 'Линия разделения';

  @override
  String get scannerCaptureBookLoading => 'Готовим развороты';

  @override
  String scannerCaptureTextProgress(int done, int total) {
    return 'Распознано $done из $total';
  }

  @override
  String scannerCaptureTextWords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count слова',
      many: '$count слов',
      few: '$count слова',
      one: '$count слово',
    );
    return '$_temp0';
  }

  @override
  String get scannerCaptureTextSaveAll => 'Сохранить всё';

  @override
  String get scannerCaptureTextSaveHint =>
      'Страницы сохранятся в PDF в «Мои сканы».';

  @override
  String get scannerCaptureTextSaved => 'Сохранено';

  @override
  String get scannerCaptureTextFile => 'Отправить файлом';

  @override
  String get scannerCaptureTextFileLead => 'В каком формате отправить текст?';

  @override
  String get scannerCaptureTextWord => 'Документ Word';

  @override
  String get scannerCaptureTextWordHint => 'DOCX · можно редактировать';

  @override
  String get scannerCaptureTextTxt => 'Текстовый файл';

  @override
  String get scannerCaptureTextTxtHint => 'TXT · откроется в любом приложении';

  @override
  String get scannerCaptureTextFileFailed =>
      'Не удалось подготовить файл. Попробуйте ещё раз.';

  @override
  String get scannerCaptureTextPageFailed =>
      'Эту страницу не удалось распознать';

  @override
  String get scannerCaptureTextPageEmpty => 'На этой странице нет текста';

  @override
  String get scannerCaptureTextCopyPage => 'Копировать текст страницы';

  @override
  String get scannerCaptureTextUnavailable =>
      'На этом телефоне распознать текст нельзя';

  @override
  String get scannerCaptureTextModel =>
      'Для распознавания нужно загрузить модель. Включите интернет и попробуйте снова.';

  @override
  String get scannerCapturePhotoHeadline => 'Сделайте или выберите фото';

  @override
  String get scannerCapturePhotoLead =>
      'Смотрите прямо в камеру. Свет должен падать на лицо ровно.';

  @override
  String get scannerCapturePhotoTake => 'Сфотографировать';

  @override
  String get scannerCapturePhotoTakeHint => 'Откроется камера';

  @override
  String get scannerCapturePhotoPick => 'Выбрать из галереи';

  @override
  String get scannerCapturePhotoPickHint => 'Из готовых фото';

  @override
  String get scannerCapturePhotoPreparing => 'Готовим фото';

  @override
  String get scannerCapturePhotoNoPerson =>
      'На фото не найден человек. Выберите другое фото.';

  @override
  String get scannerCapturePhotoSize => 'Размер';

  @override
  String get scannerCapturePhotoBackground => 'Цвет фона';

  @override
  String get scannerCapturePhotoBgWhite => 'Белый';

  @override
  String get scannerCapturePhotoBgBlue => 'Голубой';

  @override
  String get scannerCapturePhotoBgGrey => 'Серый';

  @override
  String get scannerCapturePhotoSize3x4 => '3×4 см';

  @override
  String get scannerCapturePhotoSize35x45 => '3,5×4,5 см';

  @override
  String get scannerCapturePhotoSize5x5 => '5×5 см';

  @override
  String get scannerCapturePhotoSize4x6 => '4×6 см';

  @override
  String get scannerCapturePhotoSize3x4Hint => 'Для большинства документов';

  @override
  String get scannerCapturePhotoSize35x45Hint => 'Паспорт и виза';

  @override
  String get scannerCapturePhotoSize5x5Hint => 'Виза США, 2×2 дюйма';

  @override
  String get scannerCapturePhotoSize4x6Hint => 'Удостоверения и личное дело';

  @override
  String get scannerCapturePhotoGuide =>
      'Поместите голову в овал. Двигайте фото или увеличивайте двумя пальцами.';

  @override
  String get scannerCapturePhotoFit => 'Авто';

  @override
  String get scannerCapturePhotoChange => 'Другое фото';

  @override
  String get scannerCapturePhotoResultTitle => 'Фото готово';

  @override
  String get scannerCapturePhotoResultLead =>
      'Выберите одно фото или лист для печати.';

  @override
  String get scannerCapturePhotoSingle => 'Одно фото';

  @override
  String scannerCapturePhotoSingleHint(String size) {
    return 'JPG · $size';
  }

  @override
  String get scannerCapturePhotoSheetA4 => 'Лист A4';

  @override
  String get scannerCapturePhotoSheet10x15 => 'Фотобумага 10×15 см';

  @override
  String scannerCapturePhotoCopies(int count) {
    return '$count фото';
  }

  @override
  String get scannerCapturePhotoSaveScans => 'Сохранить в «Мои сканы»';

  @override
  String get scannerCapturePhotoFailed =>
      'Не удалось подготовить фото. Попробуйте ещё раз.';

  @override
  String get scannerCapturePhotoFrame => 'Рамка фото';

  @override
  String get scannerDocRetake => 'Переснять';

  @override
  String get scannerDocRotateLeft => 'Влево';

  @override
  String get scannerDocAnnotate => 'Аннотация';

  @override
  String get scannerDocDone => 'Готово';

  @override
  String get scannerDocCompare => 'Сравнить';

  @override
  String get scannerDocCompareOriginal => 'Оригинал';

  @override
  String get scannerDocCompareResult => 'Результат';

  @override
  String get scannerDocPrev => 'Предыдущая страница';

  @override
  String get scannerDocNext => 'Следующая страница';

  @override
  String get scannerDocDeletePage => 'Удалить страницу';

  @override
  String get scannerDocRetakeHint =>
      'Вместо страницы будет сделан новый снимок';

  @override
  String get scannerDocAdd => 'Добавить';

  @override
  String get scannerDocEdit => 'Редактировать';

  @override
  String get scannerDocWord => 'В Word';

  @override
  String get scannerDocSignAction => 'Подписать';

  @override
  String get scannerDocContinue => 'Продолжить добавлять страницы';

  @override
  String get scannerDocGrid => 'Сеткой';

  @override
  String get scannerDocList => 'Списком';

  @override
  String get scannerDocSelect => 'Выбрать';

  @override
  String get scannerDocSelectAll => 'Выбрать все';

  @override
  String get scannerDocSelectNone => 'Снять выбор';

  @override
  String get scannerDocSelectHint => 'Выберите страницы';

  @override
  String get scannerDocMore => 'Ещё';

  @override
  String get scannerDocSendElsewhere => 'Отправить в файлы или чат';

  @override
  String get scannerDocViewPdf => 'Просмотр PDF';

  @override
  String get scannerDocShareImages => 'Поделиться как изображения';

  @override
  String get scannerDocSaved => 'Сохранено в «Мои сканы»';

  @override
  String get scannerDocWordWorking => 'Распознаём текст…';

  @override
  String get scannerDocWordFailed => 'Не удалось подготовить документ Word';

  @override
  String get scannerDocWordEmpty => 'На страницах не найден текст';

  @override
  String get scannerDocOpenFailed => 'Не удалось открыть скан';

  @override
  String get scannerDocLeaveTitle => 'Сохранить изменения?';

  @override
  String get scannerDocLeaveLead => 'Изменения в документе ещё не сохранены.';

  @override
  String get scannerDocLeaveSave => 'Сохранить';

  @override
  String get scannerDocLeaveDiscard => 'Выйти без сохранения';

  @override
  String scannerDocSelected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Выбрано $count',
      many: 'Выбрано $count',
      few: 'Выбрано $count',
      one: 'Выбрана $count',
    );
    return '$_temp0';
  }

  @override
  String scannerDocPagesDeleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Удалено $count страницы',
      many: 'Удалено $count страниц',
      few: 'Удалено $count страницы',
      one: 'Удалена $count страница',
    );
    return '$_temp0';
  }

  @override
  String scannerDocPageBadge(int page, int total) {
    return '$page/$total';
  }

  @override
  String scannerDocPageLabel(int page, int total) {
    return 'Страница $page из $total';
  }

  @override
  String get scannerEditorTitle => 'Редактирование';

  @override
  String get scannerEditorTool => 'Правка';

  @override
  String get scannerEditorUndo => 'Отменить';

  @override
  String get scannerEditorRedo => 'Повторить';

  @override
  String get scannerEditorApply => 'Применить';

  @override
  String get scannerEditorDiscardTitle => 'Не сохранять правки?';

  @override
  String get scannerEditorDiscardLead => 'Неприменённые изменения пропадут.';

  @override
  String get scannerEditorSelect => 'Выбор';

  @override
  String get scannerEditorPen => 'Ручка';

  @override
  String get scannerEditorMarker => 'Маркер';

  @override
  String get scannerEditorErase => 'Ластик';

  @override
  String get scannerEditorRect => 'Рамка';

  @override
  String get scannerEditorArrow => 'Стрелка';

  @override
  String get scannerEditorText => 'Текст';

  @override
  String get scannerEditorSign => 'Подпись';

  @override
  String get scannerEditorWatermark => 'Водяной знак';

  @override
  String get scannerEditorAdjust => 'Настройка';

  @override
  String get scannerEditorBrightness => 'Яркость';

  @override
  String get scannerEditorContrast => 'Контраст';

  @override
  String get scannerEditorSelectHint =>
      'Нажмите на элемент, чтобы двигать, увеличить или удалить его.';

  @override
  String get scannerEditorSelectedHint =>
      'Двигайте пальцем. Двумя пальцами можно увеличить или повернуть.';

  @override
  String get scannerEditorTextTitle => 'Добавить текст';

  @override
  String get scannerEditorTextHint => 'Введите текст';

  @override
  String get scannerEditorAdd => 'Добавить';

  @override
  String get scannerEditorSignTitle => 'Поставить подпись';

  @override
  String get scannerEditorSignLead => 'Нарисуйте подпись пальцем.';

  @override
  String get scannerEditorSignHere => 'Распишитесь здесь';

  @override
  String get scannerEditorClear => 'Очистить';

  @override
  String get scannerEditorPlace => 'Поставить';

  @override
  String get scannerEditorWatermarkHint => 'Например: КОПИЯ';

  @override
  String get scannerEditorWatermarkTiled => 'По всему листу';

  @override
  String get scannerEditorOpacity => 'Прозрачность';

  @override
  String get scannerEditorRemove => 'Убрать';

  @override
  String get scannerEditorStudioPages => 'Все страницы';

  @override
  String get scannerEditorStudioOcr => 'Распознать';

  @override
  String get scannerEditorStudioPreparing => 'Готовим снимок';

  @override
  String get scannerEditorCameraHint => 'Поместите документ в рамку';

  @override
  String get scannerEditorCameraCropping => 'Обрезаем документ';

  @override
  String get scannerEditorCameraFlash => 'Вспышка';

  @override
  String get scannerEditorCameraShoot => 'Сделать снимок';

  @override
  String get scannerEditorMarkDelete => 'Удалить элемент';

  @override
  String get scannerEditorMarkResize => 'Масштаб и поворот';

  @override
  String get scannerEditorMarkRotate => 'Повернуть';

  @override
  String get scannerEditorPageMenu => 'Действия со страницей';

  @override
  String get scannerEditorClearMarks => 'Убрать пометки';

  @override
  String get scannerEditorPageOnly => 'Только для этой страницы';

  @override
  String get scannerEditorSharpness => 'Чёткость';

  @override
  String get scannerEditorEnhancing => 'Улучшаем чёткость';

  @override
  String get scannerHubDocument => 'Документ';

  @override
  String get scannerHubDocumentLead => 'Края находятся и выравниваются сами';

  @override
  String get scannerHubIdCard => 'ID-карта';

  @override
  String get scannerHubIdCardLead =>
      'Обе стороны на одном листе в реальном размере';

  @override
  String get scannerHubBook => 'Книга';

  @override
  String get scannerHubBookLead => 'Разворот делится на две страницы';

  @override
  String get scannerHubText => 'Текст';

  @override
  String get scannerHubTextLead => 'Надписи на странице становятся текстом';

  @override
  String get scannerHubModesTitle => 'Что сканируем?';

  @override
  String get scannerHubModesHint =>
      'Удерживайте, чтобы выбрать тип сканирования';

  @override
  String get scannerHubSearch => 'Поиск по названию';

  @override
  String get scannerHubRecent => 'Недавние';

  @override
  String get scannerHubNoResults => 'Документов с таким названием нет';

  @override
  String get scannerHubTips =>
      'Положите документ на ровную поверхность при хорошем свете. Камера сама найдёт края. После сохранения PDF можно отправить.';

  @override
  String get screenPrivacyCapturedTitle => 'Идёт запись экрана';

  @override
  String get screenPrivacyCapturedText =>
      'Пока идёт запись или трансляция экрана, образец документа скрыт. Остановите её — и текст вернётся.';

  @override
  String get screenPrivacyScreenshot =>
      'Образец документа защищён, на снимке экрана его не видно.';

  @override
  String get screenPrivacyFailedTitle =>
      'Не удалось включить защищённый просмотр';

  @override
  String get screenPrivacyFailedText =>
      'Образец документа показывается только в защищённом режиме. Попробуйте ещё раз.';

  @override
  String get securityTitle => 'Безопасность';

  @override
  String get securityStatusBoth => 'Включены 2FA и блокировка приложения';

  @override
  String get securityStatusTfa => '2FA включена';

  @override
  String get securityStatusLock => 'Блокировка приложения включена';

  @override
  String get securityStatusOff => 'Защита не включена';

  @override
  String get securityLockGroup => 'Блокировка приложения';

  @override
  String get securityLockLead =>
      'Даже если телефон окажется в чужих руках, данные в приложении останутся закрытыми.';

  @override
  String get securityPinSwitch => 'Блокировка PIN-кодом';

  @override
  String get securityPinSwitchHint =>
      'При входе в приложение запрашивается 4-значный PIN-код';

  @override
  String get securityBioRowFace => 'Вход по Face ID';

  @override
  String get securityBioRowTouch => 'Вход по Touch ID';

  @override
  String get securityBioNameFace => 'Face ID';

  @override
  String get securityBioNameTouch => 'Touch ID';

  @override
  String get securityBioNameFinger => 'Вход по отпечатку';

  @override
  String get securityBioNameFaceUnlock => 'Вход по лицу';

  @override
  String get securityBioNameBoth => 'Вход по отпечатку или лицу';

  @override
  String get securityBioNameOther => 'Биометрический вход';

  @override
  String get securityBioHint => 'Без PIN-кода, за секунду';

  @override
  String get securityBioUnavailable =>
      'Не настроено на телефоне или нет разрешения';

  @override
  String get securityBioWeak =>
      'Биометрия на этом телефоне недостаточно надёжна';

  @override
  String get securityBioOpenSettings => 'Открыть настройки';

  @override
  String get securityAutoLock => 'Автоблокировка';

  @override
  String get securityAutoLockSheet =>
      'Когда блокировать после выхода из приложения?';

  @override
  String get securityAutoLockNow => 'Сразу';

  @override
  String get securityAutoLockNowHint => 'Как только вы выйдете из приложения';

  @override
  String securityAutoLockMinutes(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Через $n минуты',
      many: 'Через $n минут',
      few: 'Через $n минуты',
      one: 'Через $n минуту',
    );
    return '$_temp0';
  }

  @override
  String get securityChangePin => 'Сменить PIN-код';

  @override
  String get securityLockOffDone => 'Блокировка приложения выключена';

  @override
  String get securityBioEnableFailed =>
      'Не удалось подтвердить. Попробуйте ещё раз';

  @override
  String get securitySaveFailed =>
      'Не удалось сохранить настройку. Попробуйте ещё раз';

  @override
  String get securityLoadFailed => 'Не удалось загрузить настройки блокировки';

  @override
  String get securityPinCreateTitle => 'Придумайте PIN-код';

  @override
  String get securityPinCreateText => '4 цифры, которые знаете только вы';

  @override
  String get securityPinRepeatTitle => 'Повторите PIN-код';

  @override
  String get securityPinRepeatText => 'Введите ещё раз, чтобы не ошибиться';

  @override
  String get securityPinMismatch => 'PIN-коды не совпали. Придумайте заново';

  @override
  String get securityPinWeak => 'Такой PIN-код легко угадать. Выберите другой';

  @override
  String get securityPinCurrentTitle => 'Введите текущий PIN-код';

  @override
  String get securityPinNewTitle => 'Придумайте новый PIN-код';

  @override
  String get securityPinOffTitle =>
      'Введите PIN-код, чтобы выключить блокировку';

  @override
  String get securityPinVerifyTitle => 'Введите PIN-код, чтобы продолжить';

  @override
  String get securityPinDoneTitle => 'Блокировка включена';

  @override
  String get securityPinDoneText =>
      'Теперь при входе в приложение будет запрашиваться PIN-код.';

  @override
  String get securityBioOfferText =>
      'В следующий раз можно войти мгновенно, без кода.';

  @override
  String get securityBioEnableFace => 'Включить Face ID';

  @override
  String get securityBioEnableTouch => 'Включить Touch ID';

  @override
  String get securityBioEnableOther => 'Включить биометрический вход';

  @override
  String get securityLater => 'Позже';

  @override
  String get securityPinChangedTitle => 'PIN-код изменён';

  @override
  String get securityPinChangedText => 'В следующий раз вводите новый PIN-код.';

  @override
  String get securityLockTitle => 'Введите PIN-код';

  @override
  String get securityLockA11y => 'Приложение заблокировано';

  @override
  String securityLockDigitsA11y(int count, int total) {
    return 'PIN-код: $count из $total';
  }

  @override
  String get securityLockVerifying => 'Проверяем';

  @override
  String get securityLockWrong => 'Неверный PIN-код';

  @override
  String securityLockWarnSignOut(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Ещё $n ошибки — и вы выйдете из аккаунта',
      many: 'Ещё $n ошибок — и вы выйдете из аккаунта',
      few: 'Ещё $n ошибки — и вы выйдете из аккаунта',
      one: 'Последняя попытка: при ошибке вы выйдете из аккаунта',
    );
    return '$_temp0';
  }

  @override
  String get securityLockCooldown => 'Слишком много попыток. Подождите';

  @override
  String securityLockCooldownA11y(String time) {
    return 'Повторите через $time';
  }

  @override
  String get securityVerifyFailed => 'Не удалось проверить. Введите ещё раз';

  @override
  String get securityLockForgot => 'Забыли PIN-код?';

  @override
  String get securityForgotTitle => 'Сброс PIN-кода';

  @override
  String get securityForgotText =>
      'Вы выйдете из аккаунта и снова войдёте по номеру телефона и паролю. Блокировка отключится. Её можно снова включить в разделе «Безопасность».';

  @override
  String get securityForgotConfirm => 'Выйти и войти заново';

  @override
  String get securitySignedOutTitle => 'Выполнен выход из аккаунта';

  @override
  String securitySignedOutText(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'PIN-код введён неверно $n раза',
      many: 'PIN-код введён неверно $n раз',
      few: 'PIN-код введён неверно $n раза',
      one: 'PIN-код введён неверно $n раз',
    );
    return '$_temp0. Чтобы защитить ваши данные, выполнен выход из аккаунта. Войдите снова по номеру телефона и паролю.';
  }

  @override
  String get securityGotIt => 'Понятно';

  @override
  String get securityReadErrorTitle => 'Не удалось проверить блокировку';

  @override
  String get securityReadErrorText =>
      'В целях безопасности выйдите из аккаунта и войдите снова.';

  @override
  String get securityBioFailed => 'Не удалось подтвердить. Введите PIN-код';

  @override
  String securityBioLocked(String method) {
    return '$method временно заблокирован. Введите PIN-код';
  }

  @override
  String securityBioGone(String method) {
    return '$method недоступен. Введите PIN-код';
  }

  @override
  String securityBioChanged(String method) {
    return 'Биометрические данные на телефоне изменились. В целях безопасности $method отключён. Введите PIN-код.';
  }

  @override
  String get securityBioReasonUnlock => 'Подтвердите, чтобы войти в приложение';

  @override
  String get securityBioReasonEnable =>
      'Подтвердите, чтобы включить биометрический вход';

  @override
  String get securityBioUsePin => 'Ввести PIN-код';

  @override
  String get securityLockIncomingCall =>
      'Входящий звонок. Разблокируйте, чтобы ответить';

  @override
  String get securityStepUpTitle => 'Подтвердите действие';

  @override
  String get securityStepUpLead =>
      'Это важное действие. Чтобы продолжить, введите код подтверждения.';

  @override
  String securityStepUpSent(String method) {
    return 'Код отправлен через $method. Введите его, и действие продолжится.';
  }

  @override
  String get securityStepUpSentPlain =>
      'Код отправлен. Введите его, и действие продолжится.';

  @override
  String get sellerCabinetRoleAdvocate => 'Адвокат';

  @override
  String get sellerCabinetRoleLawyer => 'Юрист';

  @override
  String get sellerCabinetPendingTitle =>
      'Аккаунт ожидает одобрения администратора';

  @override
  String sellerCabinetLimitedReason(String reason) {
    return 'Причина: $reason';
  }

  @override
  String get sellerCabinetStatusTitle => 'Статус аккаунта';

  @override
  String get sellerCabinetStatusApproved => 'Подтверждён';

  @override
  String get sellerCabinetStatusUnknown => 'Статус неизвестен';

  @override
  String get sellerCabinetRegion => 'Регион';

  @override
  String get sellerCabinetOnboardingDoneLead =>
      'Все шаги заполнены. Профиль на проверке.';

  @override
  String get sellerCabinetOnboardingEmpty => 'Пока нет шагов для выполнения.';

  @override
  String get sellerCabinetStepProfile => 'Профиль';

  @override
  String get sellerCabinetStepDocuments => 'Документы';

  @override
  String get sellerCabinetStepServices => 'Услуги';

  @override
  String sellerCabinetStepN(int n) {
    return 'Шаг $n';
  }

  @override
  String get sellerCabinetStepDone => 'Выполнено';

  @override
  String get sellerCabinetStepRequired => 'Обязательно';

  @override
  String get sellerCabinetStepOptional => 'Необязательно';

  @override
  String get sellerCabinetStepFill => 'Заполнить';

  @override
  String get sellerCabinetDocUpload => 'Загрузить документ';

  @override
  String get sellerCabinetDocUploading => 'Загрузка…';

  @override
  String get sellerCabinetDocUploaded => 'Документ загружен.';

  @override
  String get sellerCabinetDocTooBig => 'Файл больше 15 МБ.';

  @override
  String get sellerCabinetDocType => 'Только PDF, JPG или PNG до 15 МБ.';

  @override
  String get sellerCabinetSubmit => 'Отправить на проверку';

  @override
  String get sellerCabinetSubmitted =>
      'Заявка отправлена модератору. Проверка в течение 24 часов.';

  @override
  String get sellerCabinetSubmitProcess => 'Отправляем заявку модератору.';

  @override
  String get sellerCabinetSubmitDoneTitle => 'Заявка отправлена';

  @override
  String get sellerCabinetSubmitDoneText =>
      'Её рассмотрят в течение 24 часов. После проверки откроются заказы.';

  @override
  String get sellerCabinetReviewDoneText =>
      'Оператор проверит. Результат появится на этой странице.';

  @override
  String get sellerCabinetLicDoneTitle => 'Удостоверение отправлено';

  @override
  String get sellerCabinetAchDoneTitle => 'Достижение отправлено';

  @override
  String get sellerCabinetSubmitIncomplete =>
      'Сначала завершите все обязательные шаги.';

  @override
  String get sellerCabinetIdentityWebOnly =>
      'Подтвердите личность через OneID или MyID на сайте.';

  @override
  String get sellerCabinetToday => 'Сегодня';

  @override
  String get sellerCabinetFinance => 'Финансовое состояние';

  @override
  String get sellerCabinetMetricsTitle => 'Мои показатели';

  @override
  String sellerCabinetMinutes(int n) {
    return '$n мин';
  }

  @override
  String get sellerCabinetNewOrders => 'Новые заказы';

  @override
  String get sellerCabinetNewOrdersEmpty => 'Сейчас нет заказов, ждущих ответа';

  @override
  String get sellerCabinetNewOrdersEmptyText =>
      'Новый заказ появится здесь. Время на ответ указано в его карточке.';

  @override
  String get sellerCabinetProfessionalTitle => 'Профессиональные данные';

  @override
  String get sellerCabinetPlans => 'Тарифы';

  @override
  String get sellerCabinetVerifyTitle => 'Верификация';

  @override
  String get sellerCabinetVerifyLead =>
      'Запросите значок проверенного профиля.';

  @override
  String get sellerCabinetVerifyCta => 'Запросить верификацию';

  @override
  String get sellerCabinetVerifyRequested =>
      'Верификация запрошена. Мы проверим ваш профиль.';

  @override
  String get sellerCabinetLanguages => 'Языки';

  @override
  String get sellerCabinetLawyerYears => 'Опыт как юрист (лет)';

  @override
  String get sellerCabinetStatsError =>
      'Общее число дел не может быть меньше суммы полных и частичных выигрышей.';

  @override
  String get sellerCabinetAreasTitle => 'Профессиональные направления';

  @override
  String get sellerCabinetRegionHint => 'Выберите регион';

  @override
  String get sellerCabinetDistrict => 'Район / город';

  @override
  String get sellerCabinetDistrictHint => 'например, Юнусабад';

  @override
  String get sellerCabinetStructure => 'Адвокатская структура';

  @override
  String get sellerCabinetStructureHint => 'Выберите структуру';

  @override
  String get sellerCabinetStructureByuro => 'Адвокатское бюро';

  @override
  String get sellerCabinetStructureFirma => 'Адвокатская фирма';

  @override
  String get sellerCabinetStructureHayat => 'Коллегия адвокатов';

  @override
  String get sellerCabinetOrgName => 'Название структуры';

  @override
  String get sellerCabinetOrgNameHint => 'Название бюро / фирмы или адрес';

  @override
  String get sellerCabinetPreAdvocateYears => 'Опыт до адвокатуры (лет)';

  @override
  String get sellerCabinetPracticeStartedAt => 'Дата статуса адвоката';

  @override
  String get sellerCabinetEducationHint => 'Университет, степень';

  @override
  String get sellerCabinetBioHint =>
      'Например: член коллегии адвокатов г. Ташкента, 9 лет практики. Специализация — гражданские и семейные споры, наследство и имущество; представлял клиентов в суде более чем по 200 делам.';

  @override
  String get sellerCabinetFixErrors => 'Исправьте отмеченные поля.';

  @override
  String get sellerCabinetSaved => 'Профиль сохранён.';

  @override
  String get sellerCabinetRegionTashkent => 'город Ташкент';

  @override
  String get sellerCabinetRegionSamarkand => 'Самарканд';

  @override
  String get sellerCabinetRegionFergana => 'Фергана';

  @override
  String get sellerCabinetRegionBukhara => 'Бухара';

  @override
  String get sellerCabinetRegionNamangan => 'Наманган';

  @override
  String get sellerCabinetRegionAndijan => 'Андижан';

  @override
  String get sellerCabinetRegionKashkadarya => 'Кашкадарья';

  @override
  String get sellerCabinetRegionKhorezm => 'Хорезм';

  @override
  String get sellerCabinetRegionJizzakh => 'Джизак';

  @override
  String get sellerCabinetRegionNavoi => 'Навои';

  @override
  String get sellerCabinetRegionKarakalpakstan => 'Республика Каракалпакстан';

  @override
  String get sellerCabinetRegionSyrdarya => 'Сырдарья';

  @override
  String get sellerCabinetRegionSurkhandarya => 'Сурхандарья';

  @override
  String get sellerCabinetRegionTashkentRegion => 'Ташкентская область';

  @override
  String get sellerCabinetLangUz => 'Узбекский';

  @override
  String get sellerCabinetLangRu => 'Русский';

  @override
  String get sellerCabinetLangEn => 'Английский';

  @override
  String get sellerCabinetLangKaa => 'Каракалпакский';

  @override
  String get sellerCabinetLangTr => 'Турецкий';

  @override
  String get sellerCabinetLangAr => 'Арабский';

  @override
  String get sellerCabinetAreasSearch => 'Поиск направлений';

  @override
  String sellerCabinetAreasSelected(int n) {
    return 'Выбрано: $n';
  }

  @override
  String get sellerCabinetAreasAdvocateOnly => 'Только адвокаты';

  @override
  String get sellerCabinetServicesAdd => 'Добавить услугу';

  @override
  String get sellerCabinetServiceActive => 'Активна';

  @override
  String get sellerCabinetServicePaused => 'На паузе';

  @override
  String get sellerCabinetServiceInactive => 'Неактивна';

  @override
  String get sellerCabinetServiceStatusLabel => 'Статус услуги';

  @override
  String get sellerCabinetStatusSavedActive => 'Услуга активирована';

  @override
  String get sellerCabinetStatusSavedPaused => 'Услуга поставлена на паузу';

  @override
  String get sellerCabinetStatusSavedInactive => 'Услуга деактивирована';

  @override
  String get sellerCabinetServiceAdded => 'Услуга добавлена';

  @override
  String get sellerCabinetServiceSaved => 'Изменения сохранены';

  @override
  String get sellerCabinetServiceRemoved => 'Услуга удалена';

  @override
  String get sellerCabinetRemoveTitle => 'Удалить услугу';

  @override
  String sellerCabinetRemoveText(String title) {
    return '«$title» будет убрана из списка. Услуга в каталоге не удаляется, её можно добавить снова в любой момент.';
  }

  @override
  String sellerCabinetCappedHint(String price) {
    return 'Цена ограничена: клиент платит $price.';
  }

  @override
  String get sellerCabinetServiceAddTitle => 'Добавить услугу';

  @override
  String get sellerCabinetServiceEditTitle => 'Изменить услугу';

  @override
  String get sellerCabinetServicePrice => 'Цена';

  @override
  String sellerCabinetBand(String max, String min) {
    return 'Допустимый диапазон: $min – $max';
  }

  @override
  String sellerCabinetUseRecommended(String price) {
    return 'Рекомендуемая: $price';
  }

  @override
  String get sellerCabinetNoCatalogPrice =>
      'У этой услуги нет цены в каталоге, поэтому указать цену нельзя. Услугу можно добавить без цены, но клиенты не увидят её, пока цена не появится.';

  @override
  String get sellerCabinetServiceNote => 'Описание опыта';

  @override
  String get sellerCabinetServiceNoteHelp =>
      'Клиенты увидят это в карточке услуги.';

  @override
  String get sellerCabinetServicePolicy =>
      'Я согласен с ценовой политикой: цену я задаю сам, она не превышает максимальную, а изменение касается только новых заказов.';

  @override
  String get sellerCabinetPolicyRequired =>
      'Чтобы сохранить, подтвердите согласие с ценовой политикой.';

  @override
  String get sellerCabinetPriceRequired => 'Укажите цену. Она не может быть 0.';

  @override
  String get sellerCabinetErrAboveMax =>
      'Цена превышает максимальную для этой услуги. Уменьшите цену и сохраните снова.';

  @override
  String sellerCabinetErrAboveMaxValue(String max) {
    return 'Цена не должна превышать максимальную ($max).';
  }

  @override
  String get sellerCabinetErrBelowMin =>
      'Цена ниже минимально допустимой. Повысьте цену и сохраните снова.';

  @override
  String sellerCabinetErrBelowMinValue(String min) {
    return 'Цена должна быть не ниже $min.';
  }

  @override
  String get sellerCabinetErrNoPrice =>
      'У этой услуги нет цены в каталоге, поэтому указать цену нельзя. Оставьте поле цены пустым.';

  @override
  String sellerCabinetErrRange(String max, String min) {
    return 'Цена должна быть в диапазоне $min – $max.';
  }

  @override
  String get sellerCabinetErrAdvocateOnly =>
      'Эту услугу могут добавить только адвокаты.';

  @override
  String get sellerCabinetErrPendingAccount =>
      'Управление услугами откроется после подтверждения профиля администратором.';

  @override
  String get sellerCabinetErrNotFound =>
      'Услуга или специалист не найдены. Список обновлён.';

  @override
  String get sellerCabinetCatalogCategory => 'Категория';

  @override
  String get sellerCabinetCatalogAll => 'Все категории';

  @override
  String get sellerCabinetCatalogEmpty => 'В этом разделе пока нет услуг.';

  @override
  String get sellerCabinetCatalogLocked => 'Эту услугу сейчас нельзя выбрать.';

  @override
  String get sellerCabinetCatalogAdded => 'Добавлена';

  @override
  String get sellerCabinetCatalogAdvocateOnly => 'Только адвокат';

  @override
  String sellerCabinetFromPrice(String price) {
    return 'от $price';
  }

  @override
  String get sellerCabinetServicesPendingTitle =>
      'Профиль ожидает подтверждения';

  @override
  String get sellerCabinetServicesPendingAction => 'Пройти проверку';

  @override
  String get sellerCabinetLegacyNote =>
      'Пока выберите услуги, которые оказываете. После подтверждения вы будете полностью управлять ими на этой странице.';

  @override
  String get sellerCabinetLegacyLead =>
      'Выберите юридические услуги, которые оказываете. Tezkor Himoya будет направлять вам подходящие запросы клиентов.';

  @override
  String get sellerCabinetLegacyAdvocateOnlyHidden =>
      'Услуги только для адвокатов в списке не показаны.';

  @override
  String get sellerCabinetLegacyPrices => 'Цены';

  @override
  String get sellerCabinetLegacyPricesBand =>
      'Цена — в пределах 70–100 % от рекомендованной.';

  @override
  String get sellerCabinetLegacyNoRecommended =>
      'В каталоге нет базовой цены. Цена сохраняется без проверки';

  @override
  String get sellerCabinetLegacyPolicyAgree =>
      'Согласен с условиями и ценовой политикой';

  @override
  String get sellerCabinetLegacyPolicyHint =>
      'Изменение цены влияет только на новые заказы; комиссия внутри цены.';

  @override
  String get sellerCabinetLegacyPolicyRequired =>
      'Для сохранения примите условия и ценовую политику.';

  @override
  String sellerCabinetLegacyPriceOut(String max, String min) {
    return 'Цена должна быть в допустимом диапазоне: $min – $max.';
  }

  @override
  String get sellerCabinetLegacySaved => 'Услуги сохранены';

  @override
  String get sellerCabinetWorkDays => 'Рабочие дни и время';

  @override
  String get sellerCabinetDayMon => 'Понедельник';

  @override
  String get sellerCabinetDayTue => 'Вторник';

  @override
  String get sellerCabinetDayWed => 'Среда';

  @override
  String get sellerCabinetDayThu => 'Четверг';

  @override
  String get sellerCabinetDayFri => 'Пятница';

  @override
  String get sellerCabinetDaySat => 'Суббота';

  @override
  String get sellerCabinetDaySun => 'Воскресенье';

  @override
  String get sellerCabinetDayOff => 'Выходной';

  @override
  String get sellerCabinetDeadlinesTitle => 'Сроки ответа';

  @override
  String get sellerCabinetDeadlineRange => 'Введите от 1 до 1440 минут.';

  @override
  String get sellerCabinetAvailabilitySaved => 'Рабочее время сохранено.';

  @override
  String get sellerCabinetPracticeLead =>
      'Ваш адвокатский стаж считается от даты статуса в удостоверении, без периодов приостановления. Расчёт ведёт только система Tezkor Himoya.';

  @override
  String get sellerCabinetPracticeNotSubmitted => 'Удостоверение не отправлено';

  @override
  String get sellerCabinetPracticePending => 'На проверке Tezkor Himoya';

  @override
  String get sellerCabinetPracticeApproved => 'Подтверждено';

  @override
  String get sellerCabinetPracticeRejected => 'Отклонено';

  @override
  String get sellerCabinetPracticeChanges => 'Нужна доработка';

  @override
  String get sellerCabinetVerifiedAt => 'Дата подтверждения';

  @override
  String get sellerCabinetLicCertificateNumber => 'Номер удостоверения';

  @override
  String get sellerCabinetLicIssuingAuthority => 'Выдавший орган';

  @override
  String get sellerCabinetLicHolderName => 'ФИО владельца';

  @override
  String get sellerCabinetLicLicenseNumber => 'Номер лицензии';

  @override
  String get sellerCabinetPracticeReupload => 'Отправить новое удостоверение';

  @override
  String get sellerCabinetPracticeUpload => 'Загрузить удостоверение';

  @override
  String get sellerCabinetPracticeResubmit => 'Отправить снова';

  @override
  String get sellerCabinetPracticeOnlyBackend =>
      'Стаж и даты нельзя изменить в настройках профиля. Они меняются только по подтверждённому удостоверению.';

  @override
  String get sellerCabinetSuspensions => 'Периоды приостановления';

  @override
  String get sellerCabinetSuspOpen => 'по сей день';

  @override
  String sellerCabinetDaysN(int n) {
    return '$n дн.';
  }

  @override
  String get sellerCabinetLegalBasis => 'Правовое основание';

  @override
  String get sellerCabinetSuspExcluded =>
      'Периоды приостановления не входят в стаж.';

  @override
  String get sellerCabinetAdvocateOnly =>
      'Этот раздел — только для аккаунта адвоката.';

  @override
  String get sellerCabinetLicFlowTitle => 'Удостоверение адвоката';

  @override
  String get sellerCabinetLicFlowNote =>
      'Программа прочитает документ и предложит значения. Проверьте их и при необходимости исправьте.';

  @override
  String get sellerCabinetLicSecFile => 'Файл удостоверения';

  @override
  String get sellerCabinetLicSecFileHint =>
      'Чёткий скан или фото удостоверения.';

  @override
  String get sellerCabinetLicSecData => 'Данные удостоверения';

  @override
  String get sellerCabinetLicSecDataWait =>
      'Дождитесь, пока программа прочитает…';

  @override
  String get sellerCabinetLicSecDataHint => 'Введите так, как в удостоверении.';

  @override
  String get sellerCabinetPickFile => 'Выберите файл';

  @override
  String get sellerCabinetReplaceFile => 'Выбрать другой файл';

  @override
  String sellerCabinetUploadingPct(int n) {
    return 'Загрузка… $n%';
  }

  @override
  String get sellerCabinetEvProcessing => 'Программа читает…';

  @override
  String get sellerCabinetEvAnalyzed => 'Прочитано. Проверьте значения';

  @override
  String get sellerCabinetEvManual =>
      'Программа не смогла прочитать. Введите значения сами';

  @override
  String get sellerCabinetEvUploaded => 'Загружено';

  @override
  String get sellerCabinetAiSuggestion => 'Предложение ИИ, проверьте';

  @override
  String get sellerCabinetOptional => 'необязательно';

  @override
  String get sellerCabinetLicIssueEvidence =>
      'Сначала загрузите файл удостоверения.';

  @override
  String get sellerCabinetLicIssueProcessing =>
      'Дождитесь, пока программа прочитает удостоверение.';

  @override
  String get sellerCabinetLicIssueHolder => 'Введите ФИО владельца.';

  @override
  String get sellerCabinetLicIssueCertificate => 'Введите номер удостоверения.';

  @override
  String get sellerCabinetLicIssueAuthority => 'Введите выдавший орган.';

  @override
  String get sellerCabinetLicIssueDate =>
      'Выберите дату статуса (не в будущем).';

  @override
  String get sellerCabinetLicErrFutureDate =>
      'Дата статуса не может быть в будущем.';

  @override
  String get sellerCabinetLicErrEvidenceInvalid =>
      'Файл удостоверения недействителен. Загрузите другой.';

  @override
  String get sellerCabinetLicErrAiPending => 'Программа ещё читает. Подождите.';

  @override
  String get sellerCabinetLicErrVerificationPending =>
      'Одно ваше удостоверение уже на проверке. Дождитесь результата.';

  @override
  String get sellerCabinetLicSent => 'Удостоверение отправлено на проверку.';

  @override
  String get sellerCabinetSendToReview => 'Отправить на проверку';

  @override
  String get sellerCabinetFileTooBig => 'Файл слишком большой.';

  @override
  String sellerCabinetFileTooBigMb(String mb) {
    return 'Файл слишком большой. Допустимо до $mb МБ.';
  }

  @override
  String get sellerCabinetFileTypeBad => 'Такой тип файла не принимается.';

  @override
  String get sellerCabinetAchLead =>
      'Добавьте положительный результат на стадии дела вместе с документом-основанием.';

  @override
  String get sellerCabinetAchAdd => 'Добавить достижение';

  @override
  String get sellerCabinetAchAddTitle => 'Новое достижение';

  @override
  String get sellerCabinetAchEditTitle => 'Новая версия достижения';

  @override
  String get sellerCabinetAchSent => 'Достижение отправлено на проверку.';

  @override
  String get sellerCabinetAchAdvocateOnly =>
      'Этот раздел — только для аккаунта адвоката. Войдя как адвокат, вы добавите достижения здесь.';

  @override
  String get sellerCabinetAchEmptyTitle => 'Достижений пока нет';

  @override
  String get sellerCabinetAchEmptyText =>
      'Добавьте результат на стадии доследственной проверки, дознания, предварительного следствия или суда. После проверки он появится в профиле.';

  @override
  String get sellerCabinetAchEmptyFiltered => 'Нет достижений с этим статусом';

  @override
  String get sellerCabinetSumApproved => 'Подтверждено';

  @override
  String get sellerCabinetSumPending => 'На проверке';

  @override
  String get sellerCabinetSumTotal => 'Всего';

  @override
  String get sellerCabinetAchStatusAi => 'Документы проверяются программой';

  @override
  String get sellerCabinetAchStatusPending => 'На проверке Tezkor Himoya';

  @override
  String get sellerCabinetAchStatusApproved => 'Подтверждено';

  @override
  String get sellerCabinetAchStatusChanges => 'Нужна доработка';

  @override
  String get sellerCabinetAchStatusRejected => 'Отклонено';

  @override
  String get sellerCabinetAchStatusSuperseded => 'Заменено новой версией';

  @override
  String get sellerCabinetAchPendingKeeps =>
      'Пока новая версия на проверке, в профиле остаётся прежняя подтверждённая.';

  @override
  String get sellerCabinetAchRevise => 'Создать новую версию';

  @override
  String get sellerCabinetAchNoCategory => 'Категория не указана';

  @override
  String get sellerCabinetAchAiManual =>
      'Программный анализ не выполнен. Оператор проверит вручную.';

  @override
  String get sellerCabinetAchIntroTitle => 'Что считается достижением?';

  @override
  String get sellerCabinetAchIntroText =>
      'Полный или частичный положительный результат на доследственной проверке, дознании, предварительном следствии или в суде: иск удовлетворён, обвинение или наказание смягчено, вынесен оправдательный приговор и т. п.';

  @override
  String get sellerCabinetAchStage => 'Стадия дела';

  @override
  String get sellerCabinetAchResult => 'Результат';

  @override
  String get sellerCabinetAchCategory => 'Категория услуг';

  @override
  String get sellerCabinetPickCategory => 'Выберите категорию';

  @override
  String get sellerCabinetAchDate => 'Дата результата';

  @override
  String get sellerCabinetAchDescription =>
      'Опишите, в чём именно, в каком вопросе и при каких обстоятельствах вы добились результата';

  @override
  String get sellerCabinetAchDescriptionHint =>
      'Например: в апелляции обвинение переквалифицировано на более мягкую статью, наказание назначено условно.';

  @override
  String get sellerCabinetAchNoPii =>
      'Не указывайте имя клиента, телефон, адрес и номер дела.';

  @override
  String get sellerCabinetAchProof => 'Документ-основание';

  @override
  String get sellerCabinetAchProofRule =>
      'Результат должен быть отражён в решении государственного органа или в судебном документе. Иначе достижение не засчитывается.';

  @override
  String get sellerCabinetAchPrivateNote =>
      'Документы конфиденциальны: их видите только вы и проверяющий Tezkor Himoya.';

  @override
  String get sellerCabinetAchOwnerWarning =>
      'Загрузка поддельных или искусственно созданных документов может повлечь негативные последствия. Tezkor Himoya тщательно проверяет подлинность документов и то, не созданы ли они с помощью искусственного интеллекта, мощными программными средствами.';

  @override
  String get sellerCabinetAchIssueStage => 'Выберите стадию дела.';

  @override
  String get sellerCabinetAchIssueResult => 'Выберите степень результата.';

  @override
  String get sellerCabinetAchIssueCategory => 'Выберите категорию.';

  @override
  String get sellerCabinetAchIssueDate => 'Выберите дату (не в будущем).';

  @override
  String sellerCabinetAchIssueDescription(int max, int min) {
    return 'Описание — от $min до $max символов.';
  }

  @override
  String get sellerCabinetAchIssueUploading => 'Дождитесь загрузки файлов.';

  @override
  String get sellerCabinetAchIssueFileErrors =>
      'Загрузите заново или удалите файлы с ошибкой.';

  @override
  String sellerCabinetAchIssueFiles(int n) {
    return 'Загрузите хотя бы $n файл(а) доказательств.';
  }

  @override
  String sellerCabinetAchIssueTooMany(int max) {
    return 'Не больше $max файлов.';
  }

  @override
  String get sellerCabinetAchErrFutureDate => 'Дата не может быть в будущем.';

  @override
  String get sellerCabinetAchErrCategory =>
      'Эта категория неактивна. Выберите другую.';

  @override
  String get sellerCabinetAchErrEvidenceRequired =>
      'Нужен хотя бы один файл доказательства.';

  @override
  String get sellerCabinetAchErrEvidenceInvalid =>
      'Один из файлов недействителен. Удалите его и загрузите заново.';

  @override
  String get sellerCabinetAchErrRevisionPending =>
      'Другая версия этого достижения уже на проверке.';

  @override
  String get sellerCabinetAchErrNotFound =>
      'Достижение не найдено. Список обновлён.';

  @override
  String sellerCabinetAchTooManyFiles(int n) {
    return 'Можно загрузить не больше $n файлов.';
  }

  @override
  String sellerCabinetUpToMb(String mb) {
    return 'каждый до $mb МБ';
  }

  @override
  String get sellerCabinetFlowEvidence => 'Документ';

  @override
  String get sellerCabinetFlowSubmission => 'Отправлено';

  @override
  String get sellerCabinetFlowAi => 'Анализ программы';

  @override
  String get sellerCabinetFlowOperator => 'Оператор';

  @override
  String get sellerCabinetFlowPublic => 'В профиле';

  @override
  String get sellerCabinetExpLead =>
      'Добавляйте каждое место работы отдельно. Каждое изменение проверяет Tezkor Himoya.';

  @override
  String get sellerCabinetExpAdd => 'Добавить опыт';

  @override
  String get sellerCabinetExpAddTitle => 'Новый опыт';

  @override
  String get sellerCabinetExpEditTitle => 'Изменить опыт';

  @override
  String get sellerCabinetExpEditNote => 'Правка уйдёт на новую проверку.';

  @override
  String get sellerCabinetExpVerifyNote =>
      'Ваш опыт будет проверен Tezkor Himoya.';

  @override
  String get sellerCabinetExpEmptyTitle => 'Опыт ещё не добавлен';

  @override
  String get sellerCabinetExpEmptyText =>
      'Добавьте опыт по каждому направлению. Подтверждённый опыт повышает вашу цену и рейтинг.';

  @override
  String get sellerCabinetExpStatusApproved => 'Подтверждён';

  @override
  String get sellerCabinetExpStatusPending => 'На проверке';

  @override
  String get sellerCabinetExpStatusRejected => 'Отклонён';

  @override
  String get sellerCabinetExpStatusChanges => 'Нужна доработка';

  @override
  String get sellerCabinetExpStatusCancelled => 'Отменено';

  @override
  String get sellerCabinetExpStatusSuperseded => 'Заменено';

  @override
  String sellerCabinetExpApprovedYears(String n) {
    return 'Подтверждён · лет: $n';
  }

  @override
  String get sellerCabinetHistoryOpen => 'История';

  @override
  String get sellerCabinetHistoryTitle => 'История записи';

  @override
  String get sellerCabinetHistoryVersions => 'Версии';

  @override
  String get sellerCabinetHistoryDecisions => 'Решения оператора';

  @override
  String get sellerCabinetHistoryNoVersions => 'Версий пока нет.';

  @override
  String get sellerCabinetHistoryNoDecisions => 'Решений пока нет.';

  @override
  String get sellerCabinetHistoryApproved => 'Подтверждено';

  @override
  String get sellerCabinetHistoryRejected => 'Отклонено';

  @override
  String get sellerCabinetHistoryChanges => 'Нужна доработка';

  @override
  String get sellerCabinetHistoryDecision => 'Решение';

  @override
  String sellerCabinetVersionN(String n) {
    return 'Версия $n';
  }

  @override
  String get sellerCabinetExpNow => 'по настоящее время';

  @override
  String get sellerCabinetExpPendingKeeps =>
      'Новая правка на проверке; до подтверждения действуют прежние подтверждённые данные.';

  @override
  String get sellerCabinetExpCancelPending => 'Отменить проверку';

  @override
  String get sellerCabinetExpCancelled => 'Правка на проверке отменена.';

  @override
  String get sellerCabinetExpFixAndResend => 'Исправить и отправить снова';

  @override
  String get sellerCabinetExpCategory => 'Категория';

  @override
  String get sellerCabinetCategoryLocked =>
      'При правке категорию изменить нельзя.';

  @override
  String get sellerCabinetSubcategory => 'Направление (необязательно)';

  @override
  String get sellerCabinetAnySubcategory => 'Вся категория';

  @override
  String get sellerCabinetWorkplace => 'Место работы';

  @override
  String get sellerCabinetWorkplaceHint =>
      'Например: адвокатское бюро «Адолат»';

  @override
  String sellerCabinetPositionN(int n) {
    return 'Должность $n';
  }

  @override
  String get sellerCabinetPosition => 'Должность';

  @override
  String get sellerCabinetPositionHint => 'Например: адвокат';

  @override
  String get sellerCabinetStartedAt => 'Дата начала';

  @override
  String get sellerCabinetEndedAt => 'Дата окончания';

  @override
  String get sellerCabinetIsCurrent => 'Работаю здесь сейчас';

  @override
  String get sellerCabinetDuties => 'Обязанности';

  @override
  String get sellerCabinetDutiesHint => 'Чем вы занимались на этой должности';

  @override
  String get sellerCabinetAddPosition => 'Добавить должность';

  @override
  String get sellerCabinetExpDescription => 'Описание опыта';

  @override
  String get sellerCabinetExpDescriptionHint =>
      'Например: с 2018 года веду семейные споры в адвокатском бюро «Адолат». Представлял клиентов в первой инстанции и апелляции по делам о разводе, взыскании алиментов и разделе имущества.';

  @override
  String get sellerCabinetEvidenceTitle => 'Подтверждающие файлы';

  @override
  String get sellerCabinetEvidenceHint =>
      'PDF, JPG, PNG, WEBP, DOC, DOCX · до 20 МБ';

  @override
  String sellerCabinetExpFileType(String name) {
    return 'Файл «$name» не принимается. Загрузите PDF, DOC, DOCX, JPG, PNG или WEBP.';
  }

  @override
  String sellerCabinetExpFileBig(String name) {
    return '«$name» больше 20 МБ.';
  }

  @override
  String get sellerCabinetExpIssueWorkplace => 'Укажите место работы';

  @override
  String get sellerCabinetExpIssuePosition => 'Укажите должность';

  @override
  String get sellerCabinetExpIssueStarted =>
      'Укажите дату начала (не в будущем)';

  @override
  String get sellerCabinetExpIssueEnded =>
      'Дата окончания — после начала и не позже сегодня';

  @override
  String sellerCabinetExpIssueDescription(int n) {
    return 'Описание — не меньше $n символов';
  }

  @override
  String get sellerCabinetExpErrCategory =>
      'Эту категорию нельзя выбрать. Выберите другую.';

  @override
  String get sellerCabinetExpErrSubcategory =>
      'Эту подкатегорию нельзя выбрать. Выберите подкатегорию заново.';

  @override
  String get sellerCabinetExpErrRevisionPending =>
      'Правка этого опыта уже на проверке';

  @override
  String get sellerCabinetExpErrPositions => 'Укажите хотя бы одну должность.';

  @override
  String get sellerCabinetExpErrKindMismatch =>
      'Эта правка не подходит к типу записи об опыте. Обновите страницу и попробуйте снова.';

  @override
  String get sellerCabinetExpErrEvidenceNotFound =>
      'Файл не найден. Загрузите его заново.';

  @override
  String get sellerCabinetExpErrCategoryRequired => 'Выберите категорию.';

  @override
  String get sellerCabinetExpSent => 'Отправлено на проверку.';

  @override
  String get sellerCabinetExpNoCategory => 'Категория';

  @override
  String get sellerCabinetExpTabCategory => 'В адвокатуре';

  @override
  String get sellerCabinetExpTabPre => 'До адвокатуры';

  @override
  String get sellerCabinetPreLead =>
      'Места работы до получения статуса адвоката: каждая организация — отдельная запись с несколькими должностями. Не входит в адвокатский стаж и не смешивается с опытом по категориям.';

  @override
  String get sellerCabinetPreAdd => 'Добавить организацию';

  @override
  String get sellerCabinetPreAddTitle => 'Место работы до адвокатуры';

  @override
  String get sellerCabinetPreEditTitle => 'Изменить место работы';

  @override
  String get sellerCabinetPreEmptyTitle => 'Мест работы пока нет';

  @override
  String get sellerCabinetPreEmptyText =>
      'Добавьте должности в госоргане или частной компании. Подходит и то и другое, Tezkor Himoya их проверит.';

  @override
  String get sellerCabinetPreVerifyNote =>
      'Запись проверяет Tezkor Himoya; документы не публикуются.';

  @override
  String get sellerCabinetPreWorkplace => 'Название организации';

  @override
  String get sellerCabinetPreWorkplaceHint =>
      'Например: Прокуратура г. Ташкента или ООО «Artel»';

  @override
  String get sellerCabinetPreOrg => 'Организация';

  @override
  String get sellerCabinetPaFamily => 'Семья и брак';

  @override
  String get sellerCabinetPaFamilyDivorce => 'Расторжение брака';

  @override
  String get sellerCabinetPaFamilyAlimony => 'Взыскание алиментов';

  @override
  String get sellerCabinetPaFamilyAlimonyChange =>
      'Изменение размера алиментов';

  @override
  String get sellerCabinetPaFamilyChildResidence =>
      'Определение места жительства ребёнка';

  @override
  String get sellerCabinetPaFamilyParentalRights =>
      'Установление родительских прав';

  @override
  String get sellerCabinetPaFamilyParentalRightsDeprivation =>
      'Лишение родительских прав';

  @override
  String get sellerCabinetPaFamilyParentalRightsRestoration =>
      'Восстановление родительских прав';

  @override
  String get sellerCabinetPaFamilyChildVisitation =>
      'Определение порядка общения с ребёнком';

  @override
  String get sellerCabinetPaFamilyMarriageContract => 'Брачный договор';

  @override
  String get sellerCabinetPaFamilyPropertyDivision =>
      'Раздел имущества супругов';

  @override
  String get sellerCabinetPaFamilyPaternity => 'Установление отцовства';

  @override
  String get sellerCabinetPaRealestate => 'Жильё и недвижимость';

  @override
  String get sellerCabinetPaRealestatePurchaseDueDiligence =>
      'Юридическая проверка при покупке/продаже жилья';

  @override
  String get sellerCabinetPaRealestateDocumentReview =>
      'Проверка документов на недвижимость';

  @override
  String get sellerCabinetPaRealestateOwnershipRecognition =>
      'Признание права собственности на жильё';

  @override
  String get sellerCabinetPaRealestateHousingDisputes => 'Жилищные споры';

  @override
  String get sellerCabinetPaRealestateEviction => 'Выселение';

  @override
  String get sellerCabinetPaRealestateMoveIn => 'Вселение';

  @override
  String get sellerCabinetPaRealestateLeaseContract => 'Договор аренды';

  @override
  String get sellerCabinetPaRealestateLeaseDisputes => 'Споры по аренде';

  @override
  String get sellerCabinetPaRealestateLandPlot =>
      'Вопросы, связанные с земельным участком';

  @override
  String get sellerCabinetPaRealestateConstruction =>
      'Правовые вопросы строительства';

  @override
  String get sellerCabinetPaRealestateInherited => 'Недвижимость в наследстве';

  @override
  String get sellerCabinetPaRealestateDivision => 'Раздел недвижимости';

  @override
  String get sellerCabinetPaDebt => 'Долги, деньги и взыскание';

  @override
  String get sellerCabinetPaDebtRepayment => 'Возврат долга';

  @override
  String get sellerCabinetPaDebtReceiptRecovery =>
      'Взыскание денег по расписке';

  @override
  String get sellerCabinetPaDebtLoanContract => 'Договор займа';

  @override
  String get sellerCabinetPaDebtCourtRecovery => 'Взыскание денег через суд';

  @override
  String get sellerCabinetPaDebtDamageCompensation => 'Возмещение ущерба';

  @override
  String get sellerCabinetPaDebtPenaltyRecovery => 'Взыскание пени и штрафов';

  @override
  String get sellerCabinetPaDebtUnjustEnrichment =>
      'Неосновательное обогащение';

  @override
  String get sellerCabinetPaDebtCreditDisputes => 'Кредитные споры';

  @override
  String get sellerCabinetPaDebtBankDisputes => 'Споры с банком';

  @override
  String get sellerCabinetPaDebtJudgmentEnforcement =>
      'Исполнение судебного акта';

  @override
  String get sellerCabinetPaCourt => 'Суд и споры';

  @override
  String get sellerCabinetPaCourtClaimDrafting =>
      'Подготовка искового заявления';

  @override
  String get sellerCabinetPaCourtRepresentation => 'Представительство в суде';

  @override
  String get sellerCabinetPaCourtComplaint => 'Жалоба в суд';

  @override
  String get sellerCabinetPaCourtAppeal => 'Апелляция';

  @override
  String get sellerCabinetPaCourtCassation => 'Кассация';

  @override
  String get sellerCabinetPaCourtJudgmentReview => 'Пересмотр судебного акта';

  @override
  String get sellerCabinetPaCourtEvidencePreparation =>
      'Подготовка доказательств';

  @override
  String get sellerCabinetPaCourtDocumentFiling => 'Подача документов в суд';

  @override
  String get sellerCabinetPaCourtLawyerParticipation =>
      'Обеспечение участия адвоката в суде';

  @override
  String get sellerCabinetPaCriminal => 'Уголовные дела';

  @override
  String get sellerCabinetPaCriminalLawyer => 'Адвокат по уголовному делу';

  @override
  String get sellerCabinetPaCriminalDefenseCounsel => 'Привлечение защитника';

  @override
  String get sellerCabinetPaCriminalInvestigationLawyer =>
      'Обеспечение участия адвоката на следствии';

  @override
  String get sellerCabinetPaCriminalInterrogationLawyer => 'Адвокат на допросе';

  @override
  String get sellerCabinetPaCriminalDetention =>
      'Вопросы, связанные с заключением под стражу';

  @override
  String get sellerCabinetPaCriminalComplaint => 'Жалоба по уголовному делу';

  @override
  String get sellerCabinetPaCriminalVictimProtection =>
      'Защита интересов потерпевшего';

  @override
  String get sellerCabinetPaCriminalAppeal => 'Апелляция';

  @override
  String get sellerCabinetPaCriminalCassation => 'Кассация';

  @override
  String get sellerCabinetPaCriminalDocumentAnalysis =>
      'Анализ документов по уголовному делу';

  @override
  String get sellerCabinetPaAdministrative => 'Административные дела';

  @override
  String get sellerCabinetPaAdministrativeReportAssistance =>
      'Помощь по административному протоколу';

  @override
  String get sellerCabinetPaAdministrativeFine => 'Административный штраф';

  @override
  String get sellerCabinetPaAdministrativeLawyer =>
      'Адвокат по административному делу';

  @override
  String get sellerCabinetPaAdministrativeDecisionAppeal =>
      'Обжалование решения госоргана';

  @override
  String get sellerCabinetPaAdministrativeTraffic =>
      'Дела, связанные с правилами дорожного движения';

  @override
  String get sellerCabinetPaAdministrativeCourtApplication =>
      'Обращение в административный суд';

  @override
  String get sellerCabinetPaAdministrativeAppeal =>
      'Апелляция по административному делу';

  @override
  String get sellerCabinetPaLabor => 'Трудовое право';

  @override
  String get sellerCabinetPaLaborOnboardingDocuments =>
      'Документы при приёме на работу';

  @override
  String get sellerCabinetPaLaborEmploymentContract => 'Трудовой договор';

  @override
  String get sellerCabinetPaLaborDismissalDispute => 'Спор об увольнении';

  @override
  String get sellerCabinetPaLaborWageRecovery => 'Взыскание заработной платы';

  @override
  String get sellerCabinetPaLaborReinstatement => 'Восстановление на работе';

  @override
  String get sellerCabinetPaLaborLeave => 'Трудовой отпуск';

  @override
  String get sellerCabinetPaLaborDispute => 'Трудовой спор';

  @override
  String get sellerCabinetPaLaborMaterialDamage => 'Материальный ущерб';

  @override
  String get sellerCabinetPaLaborEmployeeDispute => 'Спор с работником';

  @override
  String get sellerCabinetPaLaborEmployerProtection =>
      'Защита прав работодателя';

  @override
  String get sellerCabinetPaCompany => 'Открытие бизнеса и компания';

  @override
  String get sellerCabinetPaCompanyFormation => 'Создание компании';

  @override
  String get sellerCabinetPaCompanyFoundingDocuments =>
      'Учредительные документы';

  @override
  String get sellerCabinetPaCompanyCharterDrafting => 'Подготовка устава';

  @override
  String get sellerCabinetPaCompanyReorganization => 'Реорганизация компании';

  @override
  String get sellerCabinetPaCompanyLiquidation => 'Ликвидация компании';

  @override
  String get sellerCabinetPaCompanyFoundersAgreement =>
      'Соглашение между учредителями';

  @override
  String get sellerCabinetPaCompanyShareTransfer => 'Продажа/передача доли';

  @override
  String get sellerCabinetPaContracts => 'Договоры';

  @override
  String get sellerCabinetPaContractsDrafting => 'Заключение договора';

  @override
  String get sellerCabinetPaContractsReview => 'Проверка договора';

  @override
  String get sellerCabinetPaContractsAmendment =>
      'Внесение изменений в договор';

  @override
  String get sellerCabinetPaContractsTermination => 'Расторжение договора';

  @override
  String get sellerCabinetPaContractsService => 'Договор оказания услуг';

  @override
  String get sellerCabinetPaContractsLease => 'Договор аренды';

  @override
  String get sellerCabinetPaContractsSalePurchase => 'Договор купли-продажи';

  @override
  String get sellerCabinetPaContractsSupply => 'Договор поставки';

  @override
  String get sellerCabinetPaContractsLoan => 'Договор займа';

  @override
  String get sellerCabinetPaContractsEmployment => 'Трудовой договор';

  @override
  String get sellerCabinetPaContractsPartnership => 'Договор о сотрудничестве';

  @override
  String get sellerCabinetPaContractsNda =>
      'NDA / соглашение о конфиденциальности';

  @override
  String get sellerCabinetPaContractsPublicOffer => 'Публичная оферта';

  @override
  String get sellerCabinetPaTax => 'Налоги и таможня';

  @override
  String get sellerCabinetPaTaxConsultation => 'Налоговая консультация';

  @override
  String get sellerCabinetPaTaxDisputes => 'Налоговые споры';

  @override
  String get sellerCabinetPaTaxAuditAssistance =>
      'Правовая помощь при налоговой проверке';

  @override
  String get sellerCabinetPaTaxDebt => 'Налоговая задолженность';

  @override
  String get sellerCabinetPaTaxDecisionAppeal =>
      'Обжалование решения налогового органа';

  @override
  String get sellerCabinetPaTaxCustoms => 'Таможенные вопросы';

  @override
  String get sellerCabinetPaTaxCustomsDisputes => 'Таможенные споры';

  @override
  String get sellerCabinetPaTaxImportExport =>
      'Правовая помощь при импорте/экспорте';

  @override
  String get sellerCabinetPaDocuments => 'Документы и заявления';

  @override
  String get sellerCabinetPaDocumentsApplication => 'Подготовка заявления';

  @override
  String get sellerCabinetPaDocumentsComplaint => 'Подготовка жалобы';

  @override
  String get sellerCabinetPaDocumentsStatementOfClaim => 'Исковое заявление';

  @override
  String get sellerCabinetPaDocumentsPowerOfAttorney => 'Доверенность';

  @override
  String get sellerCabinetPaDocumentsDemandLetter => 'Претензия';

  @override
  String get sellerCabinetPaDocumentsExplanatoryNote =>
      'Объяснительная записка';

  @override
  String get sellerCabinetPaDocumentsOfficialLetter => 'Официальное письмо';

  @override
  String get sellerCabinetPaDocumentsContract => 'Договор';

  @override
  String get sellerCabinetPaDocumentsLegalOpinion => 'Правовое заключение';

  @override
  String get sellerCabinetPaDocumentsLegalReview =>
      'Правовая проверка документа';

  @override
  String get sellerCabinetPaGovDisputes => 'Споры с госорганами';

  @override
  String get sellerCabinetPaGovDisputesApplication => 'Заявление в госорган';

  @override
  String get sellerCabinetPaGovDisputesDecisionAppeal =>
      'Обжалование решения госоргана';

  @override
  String get sellerCabinetPaGovDisputesRefusalAppeal => 'Обжалование отказа';

  @override
  String get sellerCabinetPaGovDisputesAdministrativeMatters =>
      'Административные вопросы';

  @override
  String get sellerCabinetPaGovDisputesPublicServices =>
      'Правовая помощь в получении госуслуг';

  @override
  String get sellerCabinetPaGovDisputesOfficialActionAppeal =>
      'Обжалование действий/бездействия должностного лица';

  @override
  String get sellerCabinetPaInheritance => 'Наследство';

  @override
  String get sellerCabinetPaInheritanceAcceptance => 'Принятие наследства';

  @override
  String get sellerCabinetPaInheritanceRightsFormalization =>
      'Оформление права на наследство';

  @override
  String get sellerCabinetPaInheritanceDeadlineRestoration =>
      'Восстановление срока принятия наследства';

  @override
  String get sellerCabinetPaInheritanceDivision => 'Раздел наследства';

  @override
  String get sellerCabinetPaInheritanceHousing => 'Жильё в наследстве';

  @override
  String get sellerCabinetPaInheritanceDispute => 'Наследственный спор';

  @override
  String get sellerCabinetPaInheritanceWill => 'Завещание';

  @override
  String get sellerCabinetPaInheritanceWillRevocation =>
      'Отмена/изменение завещания';

  @override
  String get sellerCabinetPaInheritanceRenunciation => 'Отказ от наследства';

  @override
  String get sellerCabinetPaConsumer => 'Ущерб и права потребителей';

  @override
  String get sellerCabinetPaConsumerRightsProtection =>
      'Защита прав потребителей';

  @override
  String get sellerCabinetPaConsumerDefectiveGoods => 'Некачественный товар';

  @override
  String get sellerCabinetPaConsumerPoorService => 'Некачественная услуга';

  @override
  String get sellerCabinetPaConsumerRefund => 'Возврат денег';

  @override
  String get sellerCabinetPaConsumerWarrantyDispute => 'Спор по гарантии';

  @override
  String get sellerCabinetPaConsumerMoralDamage => 'Моральный ущерб';

  @override
  String get sellerCabinetPaConsumerMaterialDamage => 'Материальный ущерб';

  @override
  String get sellerCabinetPaConsumerTrafficAccidentDamage =>
      'Ущерб от дорожно-транспортного происшествия';

  @override
  String get sellerCabinetPaConsumerInsuranceDispute =>
      'Спор по страховой выплате';

  @override
  String get sellerCabinetPaBusinessProtection =>
      'Предпринимательство и защита бизнеса';

  @override
  String get sellerCabinetPaBusinessProtectionDisputes => 'Бизнес-споры';

  @override
  String get sellerCabinetPaBusinessProtectionPartnerDispute =>
      'Спор между партнёрами';

  @override
  String get sellerCabinetPaBusinessProtectionReceivables =>
      'Дебиторская задолженность';

  @override
  String get sellerCabinetPaBusinessProtectionCreditors =>
      'Отношения с кредиторами';

  @override
  String get sellerCabinetPaBusinessProtectionCourtDefense =>
      'Защита компании в суде';

  @override
  String get sellerCabinetPaBusinessProtectionCounterpartyCheck =>
      'Проверка контрагента';

  @override
  String get sellerCabinetPaBusinessProtectionRiskAssessment =>
      'Правовая оценка бизнес-рисков';

  @override
  String get sellerCabinetPaBusinessProtectionInspectionPreparation =>
      'Подготовка к проверкам';

  @override
  String get sellerCabinetPaBusinessProtectionOngoingLegalService =>
      'Постоянное юридическое обслуживание предприятия';

  @override
  String get sellerCabinetPaIp =>
      'Бренд, интеллектуальная собственность и интернет';

  @override
  String get sellerCabinetPaIpTrademarkRegistration =>
      'Регистрация товарного знака';

  @override
  String get sellerCabinetPaIpBrandProtection => 'Защита бренда';

  @override
  String get sellerCabinetPaIpCopyright => 'Авторское право';

  @override
  String get sellerCabinetPaIpDisputes =>
      'Споры по интеллектуальной собственности';

  @override
  String get sellerCabinetPaIpOnlineInfringement =>
      'Правонарушения в интернете';

  @override
  String get sellerCabinetPaIpContentRights => 'Права на контент';

  @override
  String get sellerCabinetPaIpDomainName =>
      'Вопросы, связанные с доменным именем';

  @override
  String get sellerCabinetPaIpLicensing => 'Лицензирование';

  @override
  String get sellerCabinetPaMigration => 'Заграница, виза и миграция';

  @override
  String get sellerCabinetPaMigrationVisa => 'Визовые вопросы';

  @override
  String get sellerCabinetPaMigrationMatters => 'Миграционные вопросы';

  @override
  String get sellerCabinetPaMigrationWorkAbroad => 'Работа за рубежом';

  @override
  String get sellerCabinetPaMigrationForeignCitizensRights =>
      'Права иностранных граждан в Узбекистане';

  @override
  String get sellerCabinetPaMigrationForeignCompanies => 'Иностранные компании';

  @override
  String get sellerCabinetPaMigrationInternationalContracts =>
      'Международные договоры';

  @override
  String get sellerCabinetPaMigrationDocumentsAbroad =>
      'Правовая помощь по документам за рубежом';

  @override
  String get sellerCabinetCatFamily => 'Семья и брак';

  @override
  String get sellerCabinetCatHousing => 'Жильё и недвижимость';

  @override
  String get sellerCabinetCatDebt => 'Долги, деньги и взыскание';

  @override
  String get sellerCabinetCatCourts => 'Суды и споры';

  @override
  String get sellerCabinetCatCriminal => 'Уголовные дела';

  @override
  String get sellerCabinetCatAdministrative => 'Административные дела';

  @override
  String get sellerCabinetCatLabour => 'Трудовое право';

  @override
  String get sellerCabinetCatBusinessStart => 'Открытие бизнеса и компании';

  @override
  String get sellerCabinetCatContracts => 'Договоры';

  @override
  String get sellerCabinetCatTax => 'Налоги и таможня';

  @override
  String get sellerCabinetCatPapers => 'Документы и заявления';

  @override
  String get sellerCabinetCatStateDisputes => 'Споры с госорганами';

  @override
  String get sellerCabinetCatInheritance => 'Наследство';

  @override
  String get sellerCabinetCatConsumer => 'Ущерб и права потребителей';

  @override
  String get sellerCabinetCatBusinessProtection =>
      'Защита предпринимателей и бизнеса';

  @override
  String get sellerCabinetCatIntellectual =>
      'Бренд, интеллектуальная собственность и интернет';

  @override
  String get sellerCabinetCatMigration => 'Зарубежье, визы и миграция';

  @override
  String get sellerCabinetCatEconomy => 'Экономика, бизнес и задолженность';

  @override
  String get sellerCabinetCatDocCriminal => 'Уголовные';

  @override
  String get sellerCabinetCatDocAdministrative => 'Административные';

  @override
  String get sellerCabinetOpenWebsite => 'Открыть сайт';

  @override
  String get sellerCabinetRatingTitle => 'Ваш рейтинг';

  @override
  String get sellerCabinetRatingExperience => 'Подтверждённый опыт';

  @override
  String get sellerCabinetQuickSchedule => 'График';

  @override
  String get sellerCabinetQuickLicense => 'Удостоверение';

  @override
  String get sellerCabinetQuickAchievements => 'Достижения';

  @override
  String get sellerCabinetQuickExperience => 'Опыт';

  @override
  String get sellerCabinetStatAdvocacy => 'Адвокатский стаж';

  @override
  String get sellerCabinetServiceMore => 'Другие действия';

  @override
  String get sellerCabinetDayShortMon => 'Пн';

  @override
  String get sellerCabinetDayShortTue => 'Вт';

  @override
  String get sellerCabinetDayShortWed => 'Ср';

  @override
  String get sellerCabinetDayShortThu => 'Чт';

  @override
  String get sellerCabinetDayShortFri => 'Пт';

  @override
  String get sellerCabinetDayShortSat => 'Сб';

  @override
  String get sellerCabinetDayShortSun => 'Вс';

  @override
  String sellerCabinetWorkDaysCount(int n) {
    return 'Рабочих дней: $n';
  }

  @override
  String get sellerCabinetDlManualTitle => 'Обычный заказ';

  @override
  String get sellerCabinetDlAutoTitle => 'Заказ от Tezkor Himoya';

  @override
  String get sellerCabinetDlSosTitle => 'SOS';

  @override
  String get sellerCabinetAllDayTitle => 'Доступен 24/7';

  @override
  String get sellerCabinetAllDayText =>
      'Принимаю заказы каждый день, круглосуточно';

  @override
  String get sellerCabinetBenefitsTitle => 'Что даёт рабочее время';

  @override
  String get sellerCabinetBenefitSeeTitle => 'Клиенты видят ваш график';

  @override
  String get sellerCabinetBenefitSeeText =>
      'Если клиент сделает заказ в нерабочее время, он заранее узнает, когда вы ответите.';

  @override
  String get sellerCabinetBenefitClockTitle =>
      'Срок считается только в рабочее время';

  @override
  String get sellerCabinetBenefitClockText =>
      'Если заказ пришёл ночью, срок связи начнёт отсчитываться с началом вашего рабочего дня.';

  @override
  String get sellerCabinetBenefitClockAllDay =>
      'Режим 24/7 включён, поэтому срок считается в любое время суток.';

  @override
  String get sellerCabinetBenefitOrdersTitle =>
      'Заказы приходят по вашему графику';

  @override
  String get sellerCabinetBenefitOrdersText =>
      'Подходящие заказы приходят с учётом вашего рабочего времени.';

  @override
  String get sellerCabinetAllDayShort => '24/7, каждый день';

  @override
  String get sellerCabinetContactTitle => 'Время ответа';

  @override
  String get sellerCabinetContactQuestion =>
      'Если вам оформят заказ, через сколько вы сможете связаться с клиентом?';

  @override
  String get sellerCabinetContactLimit => 'Не больше 30 минут.';

  @override
  String get sellerClientsTitle => 'Мои клиенты';

  @override
  String get sellerClientsSearchHints =>
      'Поиск по имени или телефону\nИмя или телефон\nПоиск';

  @override
  String get sellerClientsFilterActive => 'Активные';

  @override
  String get sellerClientsFilterRecent => 'Недавние';

  @override
  String sellerClientsCases(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n дела',
      many: '$n дел',
      few: '$n дела',
      one: '$n дело',
    );
    return '$_temp0';
  }

  @override
  String sellerClientsOrders(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n заказа',
      many: '$n заказов',
      few: '$n заказа',
      one: '$n заказ',
    );
    return '$_temp0';
  }

  @override
  String sellerClientsActive(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n активного дела',
      many: '$n активных дел',
      few: '$n активных дела',
      one: '$n активное дело',
    );
    return '$_temp0';
  }

  @override
  String sellerClientsChats(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n чата',
      many: '$n чатов',
      few: '$n чата',
      one: '$n чат',
    );
    return '$_temp0';
  }

  @override
  String sellerClientsPayments(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n платежа',
      many: '$n платежей',
      few: '$n платежа',
      one: '$n платёж',
    );
    return '$_temp0';
  }

  @override
  String get sellerClientsManualTag => 'Добавлен вручную';

  @override
  String get sellerClientsPhoneLocked => 'Телефон откроется после оплаты';

  @override
  String get sellerClientsPhoneHidden => 'Телефон скрыт';

  @override
  String sellerClientsLastActive(String date) {
    return 'Последняя активность: $date';
  }

  @override
  String get sellerClientsAdd => 'Добавить клиента';

  @override
  String get sellerClientsEmptyTitle => 'Пока нет клиентов';

  @override
  String get sellerClientsEmptyText =>
      'Клиенты появятся здесь, когда вы возьмёте дела. Клиентов вне Tezkor Himoya можно добавить вручную.';

  @override
  String get sellerClientsEmptyActive => 'Нет клиентов с активными делами';

  @override
  String get sellerClientsEmptyRecent => 'Недавней активности нет';

  @override
  String get sellerClientsNoResults => 'По этому запросу клиентов нет';

  @override
  String get sellerClientsLocked =>
      'База клиентов откроется после подтверждения аккаунта.';

  @override
  String get sellerClientsVerify => 'Пройти проверку';

  @override
  String get sellerClientsAdded => 'Клиент добавлен';

  @override
  String get sellerClientsNoName => 'Клиент';

  @override
  String get sellerClientsDetailTitle => 'Карточка клиента';

  @override
  String sellerClientsSince(String date) {
    return 'Клиент с $date';
  }

  @override
  String get sellerClientsOwnBase => 'Из вашей базы';

  @override
  String get sellerClientsOpenChat => 'Открыть приватный чат';

  @override
  String sellerClientsChatFor(String title) {
    return 'Приватный чат: $title';
  }

  @override
  String sellerClientsChatNumber(int n) {
    return 'Приватный чат $n';
  }

  @override
  String get sellerClientsChatsCaption => 'Приватные чаты';

  @override
  String get sellerClientsRequestDoc => 'Запросить документ';

  @override
  String get sellerClientsTabHistory => 'История';

  @override
  String get sellerClientsTabCases => 'Дела';

  @override
  String get sellerClientsTabOrders => 'Заказы';

  @override
  String get sellerClientsTabPayments => 'Платежи';

  @override
  String get sellerClientsTabDocuments => 'Документы';

  @override
  String get sellerClientsTabEmpty => 'Пока нет';

  @override
  String sellerClientsDeadline(String date) {
    return 'Срок: $date';
  }

  @override
  String get sellerClientsNotFound => 'Работа с этим клиентом не найдена.';

  @override
  String get sellerClientsNotes => 'Заметка';

  @override
  String get sellerClientsEventOrder => 'Заказ';

  @override
  String get sellerClientsEventCase => 'Дело';

  @override
  String get sellerClientsEventChat => 'Приватный чат';

  @override
  String get sellerClientsEventAdded => 'Клиент добавлен';

  @override
  String get sellerClientsEventOther => 'Событие';

  @override
  String get sellerClientsPayPaid => 'Оплачено';

  @override
  String get sellerClientsPayPending => 'Ожидает';

  @override
  String get sellerClientsPayProcessing => 'Обрабатывается';

  @override
  String get sellerClientsPayFailed => 'Не прошло';

  @override
  String get sellerClientsPayCancelled => 'Отменено';

  @override
  String get sellerClientsPayRefunded => 'Возвращено';

  @override
  String get sellerClientsPayPartlyRefunded => 'Частично возвращено';

  @override
  String get sellerClientsPayExpired => 'Истёк срок';

  @override
  String get sellerClientsPayUnpaid => 'Не оплачено';

  @override
  String get sellerClientsPayTelegram => 'Через Telegram';

  @override
  String get sellerClientsFormTitle => 'Новый клиент';

  @override
  String get sellerClientsFormClient => 'Клиент';

  @override
  String get sellerClientsFormParties => 'Стороны спора';

  @override
  String get sellerClientsFormOptional =>
      'Обязательно только Ф.И.О., остальные поля — по желанию.';

  @override
  String get sellerClientsName => 'Ф.И.О.';

  @override
  String get sellerClientsNameHint => 'Например, Каримов Азиз Анварович';

  @override
  String get sellerClientsNameHintShort => 'Каримов Азиз Анварович';

  @override
  String get sellerClientsNameShort =>
      'Ф.И.О. должно содержать не меньше 2 букв';

  @override
  String get sellerClientsPhone => 'Телефон';

  @override
  String get sellerClientsPinfl => 'ПИНФЛ';

  @override
  String get sellerClientsPinflHint => '14 цифр';

  @override
  String get sellerClientsPinflInvalid => 'ПИНФЛ состоит из 14 цифр';

  @override
  String get sellerClientsCompany => 'Компания';

  @override
  String get sellerClientsCompanyHint => 'Название организации';

  @override
  String get sellerClientsOpponents => 'Противная сторона';

  @override
  String get sellerClientsRepresentatives => 'Представители';

  @override
  String get sellerClientsValueHint => 'Имя или название организации';

  @override
  String get sellerClientsValuesNote =>
      'Если их несколько, добавляйте по одному или через запятую.';

  @override
  String sellerClientsValueRemove(String value) {
    return '$value: убрать';
  }

  @override
  String get sellerClientsNotesHint => 'Короткая заметка о клиенте';

  @override
  String get sellerClientsSaveError => 'Клиент не сохранён';

  @override
  String get sellerClientsCaseLabel => 'ДЕЛО';

  @override
  String get sellerClientsActiveTitle => 'Активные заказы';

  @override
  String sellerClientsActiveCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n активного заказа',
      many: '$n активных заказов',
      few: '$n активных заказа',
      one: '$n активный заказ',
    );
    return '$_temp0';
  }

  @override
  String get sellerClientsServicesTitle => 'Купленные услуги';

  @override
  String get sellerClientsPaidTotal => 'Всего оплачено';

  @override
  String sellerClientsPendingSum(String amount) {
    return 'Ожидается: $amount';
  }

  @override
  String get sellerClientsPayKindAdvance => 'Аванс';

  @override
  String get sellerClientsPayKindFull => 'Полная оплата';

  @override
  String get sellerClientsPayKindExtra => 'Доплата';

  @override
  String get sellerClientsPayKindExtension => 'Продление времени';

  @override
  String get sellerClientsChecklistTitle => 'Чек-лист';

  @override
  String sellerClientsChecklistProgress(int done, int total) {
    return 'Выполнено $done из $total';
  }

  @override
  String get sellerClientsStageFirst => 'Первый этап';

  @override
  String get sellerClientsStageLast => 'Финальный этап';

  @override
  String get sellerClientsCheckRequired => 'Обязательно';

  @override
  String get sellerClientsCheckNeedComment => 'Нужен комментарий';

  @override
  String get sellerClientsCheckNeedFile => 'Нужен файл';

  @override
  String get sellerClientsCheckNeedImage => 'Нужно фото';

  @override
  String get sellerClientsCheckSkipped => 'Пропущено с причиной';

  @override
  String get sellerClientsCheckUploadHint =>
      'Файл прикрепляется на странице заказа.';

  @override
  String get sellerClientsCheckMarkDone => 'Отметить выполненным';

  @override
  String get sellerClientsCheckUnmark => 'Снять отметку';

  @override
  String get sellerClientsCheckOpenOrder => 'Открыть на странице заказа';

  @override
  String get sellerClientsChecklistLater =>
      'Чек-лист появится здесь, когда работа начнётся.';

  @override
  String get sellerClientsChecklistPaused =>
      'Запрос на отмену на рассмотрении. Пока пункты менять нельзя.';

  @override
  String get sellerClientsChecklistError => 'Чек-лист не загрузился';

  @override
  String get sellerClientsCheckSaveError =>
      'Пункт не сохранён. Попробуйте ещё раз.';

  @override
  String get sellerClientsCheckCommentLead =>
      'Для этого пункта нужен комментарий. Коротко опишите, что сделано.';

  @override
  String get sellerClientsCheckCommentHint => 'Например, договор проверен';

  @override
  String get sellerClientsCheckCommentEmpty => 'Напишите комментарий';

  @override
  String get sellerClientsStateAnswer => 'Ждёт вашего ответа';

  @override
  String get sellerClientsStatePayment => 'Ожидается оплата клиента';

  @override
  String get sellerClientsStateStart => 'Можно начинать работу';

  @override
  String get sellerClientsStateWork => 'В работе';

  @override
  String get sellerClientsStatePaused => 'Ожидается доплата';

  @override
  String get sellerClientsStateReview => 'Отмена на рассмотрении';

  @override
  String get sellerClientsOrderOpen => 'Открыть заказ';

  @override
  String get sellerClientsOrderChat => 'Открыть чат';

  @override
  String get sellerClientsOrdersError => 'Заказы не загрузились';

  @override
  String get sellerClientsFiles => 'Файлы';

  @override
  String get sellerClientsFilesLater =>
      'Папка клиента ещё не готова. Открыты «Мои файлы».';

  @override
  String get sellerClientsFormHeroLead =>
      'Добавьте в свою базу клиента вне Tezkor Himoya.';

  @override
  String sellerClientsOrderedOn(String date) {
    return 'Заказ от $date';
  }

  @override
  String sellerClientsDocumentsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n документа',
      many: '$n документов',
      few: '$n документа',
      one: '$n документ',
    );
    return '$_temp0';
  }

  @override
  String sellerClientsEventsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n записи',
      many: '$n записей',
      few: '$n записи',
      one: '$n запись',
    );
    return '$_temp0';
  }

  @override
  String get sellerClientsGoChat => 'Перейти в чат';

  @override
  String get sellerClientsGoFiles => 'Перейти к файлам';

  @override
  String get sellerClientsHubWorks => 'Дела клиента';

  @override
  String get sellerClientsHubChecklist => 'Чек-лист';

  @override
  String get sellerClientsHubPayments => 'Платежи и история';

  @override
  String get sellerClientsHubEmpty => 'Пока нет';

  @override
  String sellerClientsHubActive(int count) {
    return 'Активных дел: $count';
  }

  @override
  String get sellerClientsPickChat => 'Какой чат открыть?';

  @override
  String get sellerClientsHubEmptyWorks => 'С этим клиентом пока нет дел.';

  @override
  String get sellerClientsHubEmptyChecklist =>
      'Нет активных дел. Чек-лист появляется в активном заказе.';

  @override
  String get sellerClientsHubEmptyPayments => 'Пока нет платежей и событий.';

  @override
  String get sellerClientsPassportFill => 'Заполнить по паспорту';

  @override
  String get sellerClientsPassportFillLead =>
      'Наведите камеру на паспорт или ID-карту. ФИО и ПИНФЛ заполнятся сами.';

  @override
  String get sellerClientsPassportFilled => 'ФИО и ПИНФЛ взяты из документа';

  @override
  String get sellerClientsPassportAgain => 'Считать заново';

  @override
  String get sellerClientsPassportTitle => 'Паспорт или ID-карта';

  @override
  String get sellerClientsPassportHint =>
      'Поместите документ в рамку. Нижние строки «<<<» должны быть внутри пунктира.';

  @override
  String get sellerClientsPassportReading => 'Считываем… Не двигайте телефон';

  @override
  String get sellerClientsPassportDone => 'Готово';

  @override
  String get sellerClientsPassportTorch => 'Фонарик';

  @override
  String get sellerClientsPassportSheetTitle => 'Данные из документа';

  @override
  String get sellerClientsPassportSheetLead =>
      'Проверьте. Если всё верно, перенесите в форму.';

  @override
  String get sellerClientsPassportApply => 'Перенести в форму';

  @override
  String get sellerClientsPassportReplace =>
      'ФИО и ПИНФЛ в форме будут заменены.';

  @override
  String get sellerClientsPassportBirth => 'Дата рождения';

  @override
  String get sellerClientsPassportDocument => 'Документ';

  @override
  String get sellerClientsPassportKindPassport => 'Паспорт';

  @override
  String get sellerClientsPassportKindId => 'ID-карта';

  @override
  String get sellerClientsPassportNoPinfl =>
      'ПИНФЛ в документе не найден. Введите его вручную.';

  @override
  String get sellerClientsPassportExpired => 'Срок действия документа истёк.';

  @override
  String get sellerClientsPassportNotSaved =>
      'Номер документа и дата рождения не сохраняются, они только для проверки.';

  @override
  String get sellerClientsPassportCameraTitle => 'Нет доступа к камере';

  @override
  String get sellerClientsPassportCameraLead =>
      'Чтобы считать паспорт, разрешите Tezkor Himoya доступ к камере в настройках.';

  @override
  String get sellerClientsPassportOpenSettings => 'Открыть настройки';

  @override
  String get sellerClientsPassportFailed =>
      'Не удалось открыть камеру. Попробуйте ещё раз.';

  @override
  String get sellerClientsHubFilesLead => 'Папка клиента';

  @override
  String get sellerClientsHubTasks => 'Задачи';

  @override
  String get sellerClientsHubTasksLead => 'Задачи по этому клиенту';

  @override
  String get sellerClientsSituation => 'Обстоятельства дела';

  @override
  String get sellerClientsSituationHint =>
      'Что произошло, когда и что нужно клиенту';

  @override
  String get sellerClientsDocsAdd => 'Прикрепить документ';

  @override
  String get sellerClientsDocsAddMore => 'Прикрепить ещё';

  @override
  String get sellerClientsDocsNote =>
      'Необязательно. Скан, фото или файл сохранятся в папке клиента.';

  @override
  String get sellerClientsDocsSheet => 'Откуда взять документ?';

  @override
  String sellerClientsDocsLimit(int n) {
    return 'Можно прикрепить не больше $n документов.';
  }

  @override
  String sellerClientsDocName(int n) {
    return 'Документ $n';
  }

  @override
  String get sellerClientsDocRemove => 'Убрать';

  @override
  String sellerClientsDocsUploading(int done, int total) {
    return 'Загружаем документы · $done/$total';
  }

  @override
  String sellerClientsDocsFailedTitle(int n) {
    return 'Клиент сохранён, не загружено документов: $n';
  }

  @override
  String get sellerClientsDocsFailedLead =>
      'Документы ждут в «Моих файлах». Откройте папку клиента и нажмите «Загрузить сюда».';

  @override
  String get sellerClientsDocsOpenFiles => 'Открыть «Мои файлы»';

  @override
  String get sellerClientsDocsLater => 'Позже';

  @override
  String get sellerClientsTileChat => 'Чат';

  @override
  String get sellerClientsRecordings => 'Записи звонков';

  @override
  String get sellerClientsRecTranscriptReady => 'Текст готов';

  @override
  String get sellerClientsRecTranscriptWait => 'Текст готовится';

  @override
  String get sellerClientsRecTranscriptFailed => 'Текст не получен';

  @override
  String get sellerHomeCalls => 'Мои звонки';

  @override
  String sellerHomeCalendarEvents(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n события',
      many: '$n событий',
      few: '$n события',
      one: '$n событие',
    );
    return '$_temp0';
  }

  @override
  String get sellerHomeSections => 'Разделы';

  @override
  String get sellerHomeInProgress => 'Дела в работе';

  @override
  String get sellerHomeSeeAll => 'Все';

  @override
  String get sellerHomeActiveOrders => 'Активные заказы';

  @override
  String get sellerHomeMyProfile => 'Мой профиль';

  @override
  String get sellerHomeEmptyTitle => 'Пока нет дел в работе';

  @override
  String get sellerHomeEmptyText =>
      'Когда клиент сделает заказ, он появится здесь. Проверьте, что клиенты видят ваши услуги.';

  @override
  String get sellerHomeEmptyWaitingText => 'Принятые заказы появятся здесь.';

  @override
  String get sellerHomeEmptyCta => 'Открыть мои услуги';

  @override
  String get sellerHomeVerifyTitle => 'Пройдите проверку';

  @override
  String sellerHomeVerifyLead(int done, int total) {
    return 'Выполнено шагов: $done из $total. После проверки клиенты смогут заказывать у вас.';
  }

  @override
  String get sellerHomeVerifyLeadPlain =>
      'Заполните профиль. После проверки клиенты смогут заказывать у вас.';

  @override
  String get sellerHomeVerifyReadyLead =>
      'Все шаги выполнены. Отправьте анкету на проверку. После неё клиенты смогут заказывать у вас.';

  @override
  String get sellerHomeVerifySubmittedTitle => 'Аккаунт на проверке';

  @override
  String get sellerHomeVerifySubmittedLead =>
      'Заявка отправлена и будет рассмотрена в течение 24 часов. После проверки откроются заказы.';

  @override
  String get sellerHomeVerifyChangesTitle => 'Нужно исправить';

  @override
  String get sellerHomeVerifyChangesLead =>
      'Проверяющий попросил исправить некоторые данные. Исправьте их и отправьте снова.';

  @override
  String get sellerHomeStepPricingLawyer => 'Цены услуг';

  @override
  String get sellerHomeStepProfileText =>
      'Укажите имя, регион и расскажите о себе';

  @override
  String get sellerHomeStepIdentityText => 'Подтверждается на сайте';

  @override
  String get sellerHomeStepDocumentsAdvocate =>
      'Загрузите адвокатское удостоверение';

  @override
  String get sellerHomeStepDocumentsLawyer => 'Загрузите диплом';

  @override
  String get sellerHomeStepServicesText =>
      'Выберите услуги, которые вы оказываете';

  @override
  String get sellerHomeStepPricingText => 'Укажите цену часовой консультации';

  @override
  String get sellerHomeStepPricingLawyerText => 'Укажите цены ваших услуг';

  @override
  String sellerHomeTrialDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Бесплатный период TH AI: осталось $n дней',
      few: 'Бесплатный период TH AI: осталось $n дня',
      one: 'Бесплатный период TH AI: остался $n день',
    );
    return '$_temp0';
  }

  @override
  String get sellerHomeTrialToday =>
      'Бесплатный период TH AI заканчивается сегодня';

  @override
  String get sellerHomeTrialEndedTitle => 'Бесплатный период TH AI закончился';

  @override
  String get sellerHomeTrialEndedText =>
      'AI-помощники работают с активной платной подпиской.';

  @override
  String get sellerHomeTrialEndedAction => 'Выбрать тариф';

  @override
  String get sellerHomeCalendarMonth => 'Показать весь месяц';

  @override
  String get sellerHomeCalendarWeek => 'Показать только эту неделю';

  @override
  String get sellerKitMenuUrgent => 'Срочные запросы';

  @override
  String get sellerKitMenuDocuments => 'Запросы документов';

  @override
  String get sellerKitMenuVerify => 'Пройти проверку';

  @override
  String get sellerKitSourceAssignment => 'Отправлено вам';

  @override
  String get sellerKitSourceOffer => 'Предложение';

  @override
  String get sellerKitSourceDocument => 'Запрос документа';

  @override
  String get sellerKitPaid => 'Оплачено';

  @override
  String get sellerKitAnswerNow => 'Ответьте';

  @override
  String get sellerKitAnswerOverText => 'Теперь заказом займётся оператор';

  @override
  String get sellerKitReadOnlyTitle => 'Приём заказов закрыт';

  @override
  String get sellerKitReadOnlyText =>
      'Ответить нельзя. Когда время выйдет, заказ перейдёт к оператору';

  @override
  String get sellerKitDeclineTitle => 'Почему отказываетесь?';

  @override
  String get sellerKitDeclineNoteNeeded =>
      'Для причины «Другое» напишите комментарий';

  @override
  String get sellerKitDocHint => 'Выполнит тот, кто возьмёт первым';

  @override
  String get sellerKitLiveTitle => 'Встреча идёт';

  @override
  String get sellerKitLiveLead => 'Клиент ждёт вас в комнате';

  @override
  String get sellerMeritsAchTitle => 'Профессиональные достижения';

  @override
  String get sellerMeritsAchFilterLabel => 'Достижения по статусу';

  @override
  String get sellerMeritsAchLiveAi =>
      'Программа проверила документы достижения.';

  @override
  String get sellerMeritsAchLiveReviewed =>
      'По вашему достижению принято решение.';

  @override
  String get sellerMeritsAchLiveChat => 'Проверяющий открыл чат по достижению.';

  @override
  String get sellerMeritsPublicText => 'Текст, который видят клиенты';

  @override
  String get sellerMeritsYourText => 'Ваше описание';

  @override
  String get sellerMeritsFilesTitle => 'Загруженные документы';

  @override
  String sellerMeritsSentOn(String date) {
    return 'Отправлено: $date';
  }

  @override
  String sellerMeritsDecidedOn(String date) {
    return 'Решение: $date';
  }

  @override
  String get sellerMeritsAchFormLead =>
      'Добавьте результат, которого вы добились на следствии или в суде.';

  @override
  String get sellerMeritsAchEditLead =>
      'Новая версия уйдёт на проверку. До решения виден прежний вариант.';

  @override
  String get sellerMeritsAchPromise =>
      'Подтверждённое достижение появится в профиле без личных данных и поднимет ваш рейтинг.';

  @override
  String get sellerMeritsAchCheck =>
      'Сначала документ проверяет программа, затем решение принимает оператор Tezkor Himoya.';

  @override
  String get sellerMeritsAchWhereWhen => 'Сфера и дата';

  @override
  String get sellerMeritsAchStory => 'О результате';

  @override
  String get sellerMeritsDescLabel => 'Описание';

  @override
  String sellerMeritsDescLeft(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Ещё не меньше $n знаков',
      one: 'Ещё не меньше $n знака',
    );
    return '$_temp0';
  }

  @override
  String sellerMeritsDescCount(int n, int max) {
    return '$n / $max';
  }

  @override
  String get sellerMeritsCategoryLoading => 'Загружаем список';

  @override
  String get sellerMeritsCategoryFailed => 'Не удалось загрузить список.';

  @override
  String get sellerMeritsAddFile => 'Добавить файл';

  @override
  String sellerMeritsFilesRange(int min, int max) {
    return 'от $min до $max файлов';
  }

  @override
  String sellerMeritsFileUploading(int percent) {
    return 'Загрузка · $percent%';
  }

  @override
  String get sellerMeritsFileDone => 'Загружен';

  @override
  String get sellerMeritsRemoveFile => 'Убрать файл';

  @override
  String get sellerMeritsSectionDone => 'Этот раздел готов';

  @override
  String get sellerMeritsExpTitle => 'Опыт работы';

  @override
  String get sellerMeritsExpLead =>
      'Добавляйте каждое место работы отдельно. Tezkor Himoya проверяет каждую запись.';

  @override
  String get sellerMeritsExpFilterLabel => 'Опыт по типу';

  @override
  String get sellerMeritsExpCategorySection => 'Адвокатская деятельность';

  @override
  String get sellerMeritsExpCategoryNote =>
      'Опыт по сфере услуг. Подтверждённый опыт влияет на цену и рейтинг.';

  @override
  String get sellerMeritsExpPreSection => 'Работа до адвокатуры';

  @override
  String get sellerMeritsExpPreNote =>
      'Места работы в госорганах или компаниях. В адвокатский опыт они не входят.';

  @override
  String get sellerMeritsExpLiveReviewed => 'По вашему опыту принято решение.';

  @override
  String get sellerMeritsExpLiveChat => 'Проверяющий открыл чат по опыту.';

  @override
  String sellerMeritsRevisions(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n редакции',
      many: '$n редакций',
      few: '$n редакции',
      one: '$n редакция',
    );
    return '$_temp0';
  }

  @override
  String get sellerMeritsExpPendingKeeps =>
      'Пока правка на проверке, действует прежняя подтверждённая версия.';

  @override
  String get sellerMeritsKindTitle => 'Какой опыт добавить?';

  @override
  String get sellerMeritsKindLead => 'Оба вида проверяет Tezkor Himoya.';

  @override
  String get sellerMeritsKindCategoryText =>
      'Место работы и должности в адвокатуре.';

  @override
  String get sellerMeritsKindPreText =>
      'Организация и должности до адвокатуры.';

  @override
  String get sellerMeritsPreFormLead =>
      'Запись проверяет Tezkor Himoya. Документы не публикуются.';

  @override
  String get sellerMeritsExpArea => 'Сфера';

  @override
  String sellerMeritsSubsN(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n направления',
      many: '$n направлений',
      few: '$n направления',
      one: '$n направление',
    );
    return '$_temp0';
  }

  @override
  String get sellerMeritsExpWork => 'Место работы и должности';

  @override
  String get sellerMeritsPreWork => 'Организация и должности';

  @override
  String get sellerMeritsPeriodNow => 'Работаю сейчас';

  @override
  String get sellerMeritsPeriodEnded => 'Работа завершена';

  @override
  String get sellerMeritsPeriodLabel => 'Статус работы';

  @override
  String get sellerMeritsDutiesOptional => 'Обязанности (необязательно)';

  @override
  String sellerMeritsRemovePosition(int n) {
    return 'Убрать должность $n';
  }

  @override
  String get sellerMeritsDurLess => 'Меньше месяца';

  @override
  String get sellerMeritsParallelNote =>
      'Если вы одновременно работали в другом месте, добавьте его отдельной записью. Пересекающиеся периоды не считаются дважды.';

  @override
  String get sellerMeritsPreParallelNote =>
      'Для каждой организации добавьте отдельную запись. Пересекающиеся периоды система объединит сама.';

  @override
  String get sellerMeritsExpStory => 'Суть опыта';

  @override
  String get sellerMeritsExpStoryHint =>
      'Кратко опишите, чем вы здесь занимались.';

  @override
  String get sellerMeritsPreStoryHint =>
      'Кратко опишите работу в этой организации.';

  @override
  String get sellerMeritsExpFilesHint =>
      'Необязательно. Если есть трудовая книжка, приказ или справка, загрузите их.';

  @override
  String get sellerMeritsWhyCheck =>
      'Tezkor Himoya сверяет документ с местом работы и датами.';

  @override
  String get sellerMeritsWhyPrivate => 'Файлы видите только вы и проверяющий.';

  @override
  String get sellerMeritsWhyGain =>
      'Подтверждённый опыт повышает доверие к профилю и ваш ценовой потолок.';

  @override
  String get sellerMeritsEmptyHint => 'Чтобы добавить, нажмите кнопку внизу.';

  @override
  String get sellerMeritsExpWorkHint =>
      'Укажите организацию и каждую должность в ней с датами.';

  @override
  String get sellerMeritsPreWorkHint =>
      'Если в организации было несколько должностей, добавьте все.';

  @override
  String get sellerMeritsExpDescHint =>
      'Например: с 2018 года представляю клиентов в судах по семейным спорам.';

  @override
  String get sellerMeritsAchDescHint =>
      'Например: в апелляции обвинение смягчили, наказание стало условным.';

  @override
  String get sellerMeritsPreDescHint =>
      'Например: в прокуратуре занимался надзором по гражданским делам.';

  @override
  String get sellerMoneyBalance => 'Баланс в Tezkor Himoya';

  @override
  String get sellerMoneyPending => 'Ожидается';

  @override
  String sellerMoneyMonthPill(String amount) {
    return 'За месяц: $amount';
  }

  @override
  String get sellerMoneyFirstPayout =>
      'Появится здесь после первого оплаченного заказа';

  @override
  String get sellerMoneyNoData => 'Данных пока нет';

  @override
  String get sellerMoneyOpenHint => 'Открыть расчёты';

  @override
  String get sellerMoneyTitle => 'Расчёты';

  @override
  String get sellerMoneyIncome => 'Доход';

  @override
  String get sellerMoneyToday => 'Доход сегодня';

  @override
  String get sellerMoneyMonth => 'Доход за месяц';

  @override
  String get sellerMoneyViaLexgo => 'Доход через Tezkor Himoya';

  @override
  String get sellerMoneyPeriodAllTime => 'За всё время';

  @override
  String get sellerMoneyPeriodMonth => 'За месяц';

  @override
  String get sellerMoneyPeriodToday => 'Сегодня';

  @override
  String get sellerMoneyStages =>
      'Tezkor Himoya перечисляет оплату по каждому заказу поэтапно.';

  @override
  String get sellerMoneyRecent => 'Последние заказы';

  @override
  String get sellerMoneyRecentLead => 'Указана полная стоимость заказа.';

  @override
  String get sellerMoneyClientPaid => 'Клиент оплатил';

  @override
  String get sellerMoneyClientWaiting => 'Ожидается оплата клиента';

  @override
  String get sellerMoneyRecentEmptyTitle => 'Заказов пока нет';

  @override
  String get sellerMoneyRecentEmptyText =>
      'Когда клиент сделает заказ, его сумма появится здесь.';

  @override
  String get sellerMoneyLocked =>
      'Расчёты откроются после подтверждения аккаунта.';

  @override
  String sellerMoneyMore(int count) {
    return 'Ещё $count';
  }

  @override
  String get sellerMoneyLess => 'Свернуть';

  @override
  String get sellerMoneyNoDate => 'Без даты';

  @override
  String get sellerMoneyToastPayoutTitle => 'Выплата отправлена';

  @override
  String get sellerMoneyToastPayoutText =>
      'Оплата за выполненную работу переведена на ваш счёт.';

  @override
  String get sellerMoneyToastPaidTitle => 'Заказ оплачен';

  @override
  String get sellerMoneyToastPaidText =>
      'Оплата клиента подтверждена. Откройте заказ, чтобы увидеть следующий шаг.';

  @override
  String get sellerMoneyToastOfferTitle => 'Новое предложение цены';

  @override
  String get sellerMoneyToastOfferText =>
      'Клиент предложил другую цену за заказ. Ответьте до истечения срока предложения.';

  @override
  String get sellerMoneyToastReworkTitle => 'Работа возвращена';

  @override
  String get sellerMoneyToastReworkText =>
      'Жалоба признана обоснованной. Заказ вернулся из «Выполнен» в «В работе». Переделайте работу.';

  @override
  String get sellerMoneyToastComplaintRefundTitle => 'По жалобе будет возврат';

  @override
  String get sellerMoneyToastComplaintRefundText =>
      'Колл-центр решил вернуть клиенту деньги.';

  @override
  String get sellerMoneyToastComplaintClosedTitle => 'Жалоба закрыта';

  @override
  String get sellerMoneyToastComplaintClosedText =>
      'Жалоба признана необоснованной. Выплата готова к переводу.';

  @override
  String get sellerMoneyToastComplaintOtherTitle => 'По жалобе принято решение';

  @override
  String get sellerMoneyToastComplaintOtherText =>
      'Решение — на странице заказа.';

  @override
  String get sellerMoneyToastReviewCreatedTitle =>
      'Запрос на отмену рассматривается';

  @override
  String get sellerMoneyToastReviewCreatedText =>
      'Оператор рассмотрит запрос, срок приостановлен.';

  @override
  String get sellerMoneyToastReviewResolvedTitle =>
      'Запрос на отмену рассмотрен';

  @override
  String get sellerMoneyToastReviewContinue => 'Работа продолжается.';

  @override
  String get sellerMoneyToastReviewNewPrice =>
      'Для заказа установлена новая цена.';

  @override
  String get sellerMoneyToastReviewCancel => 'Заказ отменён.';

  @override
  String get sellerMoneyToastReviewReassign =>
      'Заказ передан другому исполнителю.';

  @override
  String get sellerMoneyToastReviewRefund => 'Начат возврат денег клиенту.';

  @override
  String get sellerMoneyToastReviewOther =>
      'Подробности решения смотрите в заказе.';

  @override
  String get sellerMoneyToastReviewChat =>
      'Для обсуждения открыт отдельный чат с оператором.';

  @override
  String get sellerMoneyToastChatOpenedTitle => 'Открыто обсуждение';

  @override
  String get sellerMoneyToastChatOpenedText =>
      'Колл-центр открыл отдельное обсуждение отмены.';

  @override
  String get sellerMoneyToastChatClosedTitle => 'Обсуждение закрыто';

  @override
  String get sellerMoneyToastChatClosedText =>
      'История обсуждения осталась для чтения.';

  @override
  String get sellerMoneyToastReassignTitle => 'Заказ переназначен';

  @override
  String get sellerMoneyToastReassignText =>
      'Оператор переназначил заказ. Статус — на странице заказа.';

  @override
  String get sellerMoneyToastExtraApprovedTitle => 'Доплата подтверждена';

  @override
  String get sellerMoneyToastExtraApprovedText =>
      'Работа продолжается по новой цене.';

  @override
  String get sellerMoneyToastExtraRejectedTitle => 'Доплата отклонена';

  @override
  String get sellerMoneyToastExtraRejectedText =>
      'Работа продолжается на прежних условиях.';

  @override
  String get sellerMoneyToastExtraEscalatedTitle => 'Доплата у оператора';

  @override
  String get sellerMoneyToastExtraEscalatedText =>
      'Не подтверждено за 24 часа. Теперь вопрос рассмотрит оператор.';

  @override
  String get sellerMoneyToastExtraExpiredTitle => 'Срок доплаты истёк';

  @override
  String get sellerMoneyToastExtraExpiredText =>
      'Запрос не подтвердили за 24 часа.';

  @override
  String get sellerMoneyToastExtraWarningTitle => 'Срок доплаты истекает';

  @override
  String get sellerMoneyToastExtraWarningText =>
      'Скоро запрос перейдёт к оператору.';

  @override
  String get sellerMoneyToastRefundApprovedTitle =>
      'Возврат клиенту подтверждён';

  @override
  String get sellerMoneyToastRefundApprovedText =>
      'Статус оплаты — на странице заказа.';

  @override
  String get sellerMoneyToastRefundRejectedTitle => 'Возврат отклонён';

  @override
  String get sellerMoneyToastRefundRejectedText =>
      'Подробности — на странице заказа.';

  @override
  String get sellerMoneyToastRefundProcessingTitle => 'Идёт возврат клиенту';

  @override
  String get sellerMoneyToastRefundProcessingText =>
      'Оператор проводит возврат; статус виден на странице заказа.';

  @override
  String sellerMoneyCompactMln(String n) {
    return '$n млн';
  }

  @override
  String sellerMoneyCompactK(String n) {
    return '$n тыс.';
  }

  @override
  String sellerMoneyMonthShort(String amount) {
    return 'За месяц +$amount';
  }

  @override
  String get sellerMoneyHide => 'Скрыть сумму';

  @override
  String get sellerMoneyShow => 'Показать сумму';

  @override
  String get sellerMoneyHidden => 'Сумма скрыта';

  @override
  String get sellerMoneyPayoutState => 'Статус выплат';

  @override
  String get sellerMoneyReleased => 'Отправлено на выплату';

  @override
  String get sellerMoneyHeld => 'Удержано';

  @override
  String get sellerMoneyAuthor => 'Доля автора';

  @override
  String sellerMoneyAuthorPending(String amount) {
    return 'Ещё $amount ожидается';
  }

  @override
  String get sellerOrderPageNow => 'Текущий этап';

  @override
  String sellerOrderPageDue(String date) {
    return 'Срок: $date';
  }

  @override
  String get sellerOrderPageWorkDone => 'Работа выполнена';

  @override
  String get sellerOrderPageDelivered => 'Результат передан';

  @override
  String sellerOrderPageStepA11y(String step, String state) {
    return '$step. $state';
  }

  @override
  String get sellerOrderPageStepDone => 'Выполнено';

  @override
  String get sellerOrderPageStepNext => 'Ещё впереди';

  @override
  String get sellerOrderPageClientOpen => 'Открыть карточку клиента';

  @override
  String get sellerOrderPageActChat => 'Чат';

  @override
  String get sellerOrderPageActCall => 'Звонок';

  @override
  String get sellerOrderPageActDocument => 'Запросить документ';

  @override
  String get sellerOrderPageActTask => 'Добавить задачу';

  @override
  String get sellerOrderPageActSupplemental => 'Доплата';

  @override
  String get sellerOrdersCase => 'ДЕЛО';

  @override
  String get sellerOrdersStepAccept => 'Приём';

  @override
  String get sellerOrdersStepStart => 'Старт';

  @override
  String get sellerOrdersStepWork => 'Работа';

  @override
  String get sellerOrdersStepDeliver => 'Сдача';

  @override
  String sellerOrdersStepOf(int step, String label) {
    return '$step/4 · $label';
  }

  @override
  String get sellerOrdersNewEmptyTitle => 'Новых заказов нет';

  @override
  String get sellerOrdersNewEmptyText =>
      'Когда клиент оформит заказ, он появится здесь. Проверьте, что клиенты видят ваши услуги.';

  @override
  String get sellerOrdersNewEmptyCta => 'Открыть мои услуги';

  @override
  String get sellerOrdersActiveEmpty => 'Сейчас нет активных заказов';

  @override
  String get sellerOrdersDoneEmpty => 'Завершённых заказов пока нет';

  @override
  String get sellerOrdersPayWaitTitle => 'Ожидается оплата клиента';

  @override
  String get sellerOrdersPayWaitText =>
      'Начнёте работу после подтверждения оплаты';

  @override
  String get sellerOrdersNegTurnTitle => 'Ответьте на предложение цены';

  @override
  String get sellerOrdersNegWaitTitle => 'Ждём ответа клиента';

  @override
  String get sellerOrdersStartTitle => 'Начните работу';

  @override
  String get sellerOrdersStartText => 'Срок сдачи считается с начала работы';

  @override
  String get sellerOrdersPausedTitle => 'Работа приостановлена';

  @override
  String get sellerOrdersPausedText => 'Клиент рассматривает доплату';

  @override
  String get sellerOrdersDeliveredTitle => 'Результат сдан';

  @override
  String sellerOrdersCreatedAt(String date) {
    return 'Заказ оформлен: $date';
  }

  @override
  String get sellerOrdersRowDetails => 'Детали заказа';

  @override
  String get sellerOrdersRowQuestion => 'Вопрос клиента';

  @override
  String get sellerOrdersRowPayment => 'Оплата';

  @override
  String get sellerOrdersRowHistory => 'История заказа';

  @override
  String get sellerOrdersPayAmount => 'Сумма';

  @override
  String get sellerOrdersPayStatus => 'Статус';

  @override
  String get sellerOrdersDeliverAction => 'Сдать результат';

  @override
  String get sellerOrdersHistoryCreated => 'Заказ оформлен';

  @override
  String get sellerOrdersHistoryStarted => 'Работа начата';

  @override
  String get sellerOrdersHistoryLater => 'Завершится после сдачи результата';

  @override
  String get sellerOrdersDeclinedTitle => 'Вы отказались от этого заказа';

  @override
  String get sellerOrdersDeclinedText => 'Заказ передадут другому специалисту.';

  @override
  String get sellerOrdersChatReadOnly => 'Заказ закрыт. Чат только для чтения';

  @override
  String get sellerOrdersBudget => 'Бюджет клиента';

  @override
  String get sellerOrdersReason => 'Причина';

  @override
  String get sellerOrdersNote => 'Комментарий';

  @override
  String get sellerOrdersOptional => 'Необязательно';

  @override
  String get sellerOrdersAnswerAssignHint =>
      'Если время выйдет, заказ перейдёт другому специалисту';

  @override
  String get sellerOrdersAnswerOfferHint =>
      'Его может принять и другой специалист';

  @override
  String get sellerOrdersReassignedHint =>
      'Передан от другого специалиста. Прежний чат вам не виден, после принятия откроется новый';

  @override
  String sellerOrdersBusinessDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n рабочего дня',
      many: '$n рабочих дней',
      few: '$n рабочих дня',
      one: '$n рабочий день',
    );
    return '$_temp0';
  }

  @override
  String get sellerOrdersWeekendNote => 'Суббота и воскресенье не считаются';

  @override
  String sellerOrdersPausedLeft(String time) {
    return 'Осталось: $time. Пока запрос на отмену рассматривается, время не идёт.';
  }

  @override
  String get sellerOrdersOverdueTitle => 'Срок истёк';

  @override
  String sellerOrdersOverdueDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Просрочено на $n дня',
      many: 'Просрочено на $n дней',
      few: 'Просрочено на $n дня',
      one: 'Просрочено на $n день',
    );
    return '$_temp0';
  }

  @override
  String sellerOrdersOverdueHours(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Просрочено на $n часа',
      many: 'Просрочено на $n часов',
      few: 'Просрочено на $n часа',
      one: 'Просрочено на $n час',
    );
    return '$_temp0';
  }

  @override
  String get sellerOrdersReworkTitle => 'Работа возвращена';

  @override
  String sellerOrdersReworkTitleN(int n) {
    return 'Работа возвращена · $n-й раз';
  }

  @override
  String sellerOrdersReworkDue(String date) {
    return 'Срок доработки: $date';
  }

  @override
  String get sellerOrdersReworkOver => 'Срок доработки истёк';

  @override
  String get sellerOrdersReworkText =>
      'Жалоба клиента признана обоснованной. Заказ вернулся из «Выполнен» в «В работе». Исправьте недочёты и сдайте результат заново.';

  @override
  String get sellerOrdersReworkNote => 'Комментарий колл-центра';

  @override
  String sellerOrdersReworkDecided(String date) {
    return 'Решение: $date';
  }

  @override
  String get sellerOrdersReworkPayoutHeld =>
      'Итоговая выплата удерживается до повторной сдачи';

  @override
  String get sellerOrdersRatingWindowText =>
      'Время, оставшееся у клиента на оценку. Итоговая выплата — после закрытия окна.';

  @override
  String get sellerOrdersSlaTitle => 'Свяжитесь с клиентом';

  @override
  String sellerOrdersSlaLeftClock(String time) {
    return 'Осталось $time';
  }

  @override
  String sellerOrdersSlaLeftHours(int h, int m) {
    return 'Осталось $h ч $m мин';
  }

  @override
  String get sellerOrdersSlaLate => 'Срок связи истёк';

  @override
  String get sellerOrdersSlaHint =>
      'Связью считается первое сообщение, файл или звонок в чате заказа';

  @override
  String sellerOrdersSlaDone(String time, String channel) {
    return 'Вы связались: $time · $channel';
  }

  @override
  String sellerOrdersSlaDoneAt(String time) {
    return 'Вы связались: $time';
  }

  @override
  String get sellerOrdersSlaChannelChat => 'Чат';

  @override
  String get sellerOrdersSlaChannelFile => 'Файл в чате';

  @override
  String get sellerOrdersSlaChannelAudio => 'Аудиозвонок';

  @override
  String get sellerOrdersSlaChannelVideo => 'Видеозвонок';

  @override
  String get sellerOrdersCallAudio => 'Аудио';

  @override
  String get sellerOrdersCallVideo => 'Видео';

  @override
  String get sellerOrdersCallAudioHint => 'Аудиозвонок клиенту';

  @override
  String get sellerOrdersCallVideoHint => 'Видеозвонок клиенту';

  @override
  String get sellerOrdersCallAfterPayment =>
      'Аудио- и видеозвонки откроются после подтверждения оплаты';

  @override
  String get sellerOrdersCallFailed =>
      'Не удалось начать звонок. Попробуйте ещё раз.';

  @override
  String get sellerOrdersCallRefused =>
      'В этом заказе звонить нельзя. Напишите в чат.';

  @override
  String get sellerOrdersCallEndTitle => 'Текущий звонок завершится';

  @override
  String get sellerOrdersCallEndText =>
      'Сейчас идёт другой звонок. Если начать новый, он завершится.';

  @override
  String get sellerOrdersCallEndConfirm => 'Новый звонок';

  @override
  String get sellerOrdersReassignTitle => 'История переназначений';

  @override
  String sellerOrdersReassignCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n раза',
      many: '$n раз',
      few: '$n раза',
      one: '$n раз',
    );
    return '$_temp0';
  }

  @override
  String sellerOrdersReassignBy(String who) {
    return 'Специалиста заменил(а) $who';
  }

  @override
  String get sellerOrdersReassignCallCenter => 'колл-центр';

  @override
  String sellerOrdersReassignReason(String text) {
    return 'Причина: $text';
  }

  @override
  String sellerOrdersReassignFrom(String name) {
    return 'Прежний: $name';
  }

  @override
  String sellerOrdersReassignTo(String name) {
    return 'Новый: $name';
  }

  @override
  String sellerOrdersReassignAcceptedAt(String date) {
    return 'Принято: $date';
  }

  @override
  String sellerOrdersReassignDeadline(String date) {
    return 'Срок ответа: $date';
  }

  @override
  String get sellerOrdersReassignAccepted => 'Принято';

  @override
  String get sellerOrdersReassignWaiting => 'Ждём ответа';

  @override
  String get sellerOrdersReassignDeclined => 'Отклонено';

  @override
  String get sellerOrdersReassignExpired => 'Срок истёк';

  @override
  String get sellerOrdersReassignCancelled => 'Отменено';

  @override
  String get sellerOrdersReassignOther => 'Статус обновлён';

  @override
  String get sellerOrdersRulesTitle => 'Правила исполнителя';

  @override
  String get sellerOrdersRulesLead => 'Вы выполняете услугу по этим правилам.';

  @override
  String sellerOrdersRulesCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n правила',
      many: '$n правил',
      few: '$n правила',
      one: '$n правило',
    );
    return '$_temp0';
  }

  @override
  String get sellerOrdersRuleUntitled => 'Правило';

  @override
  String sellerOrdersRuleAcceptedAt(String date) {
    return 'Принято: $date';
  }

  @override
  String sellerOrdersRulesMore(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Показать ещё $n правила',
      many: 'Показать ещё $n правил',
      few: 'Показать ещё $n правила',
      one: 'Показать ещё $n правило',
    );
    return '$_temp0';
  }

  @override
  String get sellerOrdersRulesLess => 'Свернуть';

  @override
  String get sellerOrdersDocTitle => 'Документ заказа';

  @override
  String get sellerOrdersDocRequired => 'Обязательно';

  @override
  String get sellerOrdersDocOptional => 'Необязательно';

  @override
  String get sellerOrdersDocLeadCatalog =>
      'Документ готовится по шаблону Tezkor Himoya. Готовый документ будет в чате или в результате.';

  @override
  String get sellerOrdersDocLeadEditor =>
      'Документ готовится в редакторе в формате Word (DOCX).';

  @override
  String get sellerOrdersDocLeadChat =>
      'Файл документа передаётся в чате заказа.';

  @override
  String get sellerOrdersDocOpen => 'Открыть документ';

  @override
  String get sellerOrdersDocWeb => 'Документ готовится на сайте';

  @override
  String get sellerOrdersMissingNegotiation =>
      'Полные данные заказа откроются после оплаты, но на предложение цены можно ответить уже сейчас.';

  @override
  String sellerOrdersStartPreview(String date) {
    return 'Если начнёте сейчас, срок до $date';
  }

  @override
  String sellerOrdersSeesClientTitle(String title) {
    return 'Клиенту: «$title»';
  }

  @override
  String get sellerOrdersSeesYes => 'Видит клиент';

  @override
  String get sellerOrdersSeesNo => 'Видите только вы';

  @override
  String get sellerOrdersCommChat => 'Чат';

  @override
  String get sellerPackagesTitle => 'Пакеты услуг';

  @override
  String get sellerPackagesLead =>
      'Цену и состав пакета задаёт Tezkor Himoya. Вы выбираете, какой тариф выполнять.';

  @override
  String get sellerPackagesStateActive => 'Активен';

  @override
  String get sellerPackagesStatePaused => 'Приостановлен';

  @override
  String get sellerPackagesStateAvailable => 'Не включён';

  @override
  String get sellerPackagesStateBlocked => 'Не подходит';

  @override
  String get sellerPackagesTierBasic => 'Basic';

  @override
  String get sellerPackagesTierStandard => 'Standard';

  @override
  String get sellerPackagesTierPremium => 'Специалист Tezkor Himoya';

  @override
  String get sellerPackagesExtendedOk => 'Вы прошли расширенную проверку';

  @override
  String get sellerPackagesExtendedNeeded =>
      'Для этого тарифа нужна расширенная проверка';

  @override
  String get sellerPackagesNotEligible => 'Пока этот тариф включить нельзя';

  @override
  String sellerPackagesMissingServices(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count услуги пакета у вас не включены. Сначала включите их.',
      many: '$count услуг пакета у вас не включены. Сначала включите их.',
      few: '$count услуги пакета у вас не включены. Сначала включите их.',
      one: '$count услуга пакета у вас не включена. Сначала включите её.',
    );
    return '$_temp0';
  }

  @override
  String get sellerPackagesReasonExtended =>
      'Нужно пройти расширенную проверку Tezkor Himoya';

  @override
  String get sellerPackagesReasonBase => 'Ваш профиль ещё не подтверждён';

  @override
  String get sellerPackagesReasonServices =>
      'Услуги из пакета у вас не включены';

  @override
  String get sellerPackagesReasonTier =>
      'Ваш уровень не подходит для этого тарифа';

  @override
  String get sellerPackagesReasonProfile =>
      'Ваш профиль исполнителя не заполнен';

  @override
  String get sellerPackagesEnable => 'Включить';

  @override
  String get sellerPackagesDisable => 'Приостановить';

  @override
  String get sellerPackagesActivate => 'Включить снова';

  @override
  String get sellerPackagesToastEnable =>
      'Пакет включён. Теперь клиенты могут выбрать вас';

  @override
  String get sellerPackagesToastActive => 'Пакет снова включён';

  @override
  String get sellerPackagesToastDisabled =>
      'Пакет приостановлен. Новых заказов не будет';

  @override
  String get sellerPackagesTierTitle => 'Условия тарифа не выполнены';

  @override
  String get sellerPackagesTierToast =>
      'Не удалось включить тариф. Причины указаны на карточке.';

  @override
  String get sellerPackagesTierRuleUntitled => 'Условие тарифа';

  @override
  String get sellerPackagesTierNoReason => 'Это условие не выполнено.';

  @override
  String get sellerPackagesTierHint =>
      'Все условия должны выполняться одновременно. Обновите профиль и попробуйте снова.';

  @override
  String get sellerPackagesActionFailed =>
      'Действие не выполнено. Попробуйте снова.';

  @override
  String get sellerPackagesLocked =>
      'Включать пакеты могут только подтверждённые адвокаты и юристы.';

  @override
  String get sellerPackagesLoadFailed => 'Пакеты не загрузились.';

  @override
  String get sellerPackagesIncluded => 'Входит';

  @override
  String sellerPackagesSummary(int active, int total) {
    return 'Включено $active из $total';
  }

  @override
  String get sellerPackagesNoneActive => 'Ни один тариф не включён';

  @override
  String get sellerPackagesContents => 'Состав';

  @override
  String get sellerPackagesWhy => 'Почему?';

  @override
  String get sellerPackagesLockedShort => 'Пока нельзя включить';

  @override
  String get sellerProfileV3PublicView => 'Как вас видят клиенты';

  @override
  String sellerProfileV3VerifyProgress(int done, int total) {
    return 'Выполнено $done из $total шагов';
  }

  @override
  String get sellerProfileV3VerifyRequestText =>
      'Tezkor Himoya проверит профиль и поставит отметку подтверждения';

  @override
  String get sellerProfileV3VerifyAskTitle => 'Запросить подтверждение?';

  @override
  String get sellerProfileV3VerifyAskConfirm => 'Отправить запрос';

  @override
  String get sellerProfileV3ScheduleOff => 'Рабочие дни не выбраны';

  @override
  String get sellerProfileV3EditMain => 'Основное';

  @override
  String get sellerProfileV3FieldName => 'Имя и фамилия';

  @override
  String get sellerProfileV3FieldEducation => 'Образование';

  @override
  String get sellerProfileV3NameRequired => 'Укажите имя и фамилию';

  @override
  String get sellerProfileV3AdvocacyFromLicense => 'Считается по удостоверению';

  @override
  String get sellerProfileV3StructureKind => 'Тип структуры';

  @override
  String get sellerProfileV3EditBio => 'Обо мне';

  @override
  String get sellerProfileV3BioNoContacts =>
      'Номер телефона, ссылки и адрес писать нельзя.';

  @override
  String get sellerProfileV3EditCases => 'Количество дел';

  @override
  String get sellerProfileV3CasesTotal => 'Всего дел';

  @override
  String get sellerProfileV3CasesWon => 'Выиграно полностью';

  @override
  String get sellerProfileV3CasesPartial => 'Выиграно частично';

  @override
  String get sellerProfileV3CasesHint => 'Клиенты видят это в вашем профиле.';

  @override
  String get sellerProfileV3AreasEmpty =>
      'Направления не выбраны. Клиенты ищут специалиста по направлению.';

  @override
  String get sellerProfileV3AreasPick => 'Выберите';

  @override
  String get sellerProfileV3AreasAll => 'Выбрать все';

  @override
  String get sellerProfileV3RegionField => 'Область';

  @override
  String get sellerProfileV3AccountSaveFailed =>
      'Профессиональные данные сохранены, а имя, email или фото — нет. Попробуйте ещё раз.';

  @override
  String get sellerProfileV3AvailDefault =>
      'Сейчас действует стандартный график. Сохраните свой — он будет виден клиентам и учтётся в сроках ответа.';

  @override
  String get sellerProfileV3DeadlinesHint =>
      'Сроки считаются только в рабочее время.';

  @override
  String get sellerProfileV3TimeStart => 'Начало работы';

  @override
  String get sellerProfileV3TimeEnd => 'Конец работы';

  @override
  String get sellerProfileV3TimeOrder => 'Конец должен быть позже начала';

  @override
  String get sellerProfileV3DlManualText => 'Клиент сам выбрал вас';

  @override
  String get sellerProfileV3DlSosText => 'Запрос срочной помощи';

  @override
  String get sellerProfileV3DeadlineCustom => 'Другое значение, мин';

  @override
  String get sellerProfileV3LicApprovedText =>
      'Стаж адвоката отображается в вашем профиле';

  @override
  String get sellerProfileV3ReviewPendingText =>
      'Сообщим, когда будет результат';

  @override
  String get sellerProfileV3LicChangesText =>
      'Прочтите комментарий и отправьте удостоверение снова';

  @override
  String get sellerProfileV3LicRejectedText =>
      'Прочтите причину и отправьте новое удостоверение';

  @override
  String get sellerProfileV3LicNotSubmittedText =>
      'Загрузите удостоверение. После проверки стаж появится в профиле';

  @override
  String get sellerProfileV3OperatorNote => 'Комментарий оператора';

  @override
  String sellerProfileV3YearsMonths(int years, int months) {
    return '$years г. $months мес.';
  }

  @override
  String sellerProfileV3Years(int years) {
    return '$years г.';
  }

  @override
  String sellerProfileV3Months(int months) {
    return '$months мес.';
  }

  @override
  String sellerProfileV3PeriodsN(int n) {
    return 'Периодов: $n';
  }

  @override
  String get sellerProfileV3PickDate => 'Выберите дату';

  @override
  String get sellerProfileV3FilterReturned => 'Возвращены';

  @override
  String get sellerProfileV3AchApprovedText => 'Видно в вашем профиле';

  @override
  String get sellerProfileV3ReviewSteps => 'Этапы проверки';

  @override
  String get sellerProfileV3ChangesText =>
      'Прочтите комментарий, исправьте и отправьте снова';

  @override
  String get sellerProfileV3RejectedText => 'Эта запись не принята';

  @override
  String get sellerProfileV3ExpCancelTitle => 'Отменить проверку?';

  @override
  String get sellerProfileV3ExpCancelText =>
      'Отправленная правка удалится. Подтверждённые данные не изменятся.';

  @override
  String sellerProfileV3VerifyLead(int done, int total) {
    return 'Выполнено $done из $total шагов. После подтверждения клиенты смогут оформлять у вас заказы.';
  }

  @override
  String get sellerProfileV3VerifyDoneLead =>
      'Все шаги выполнены. Отправьте заявку на проверку. Tezkor Himoya рассмотрит её в течение 24 часов.';

  @override
  String get sellerProfileV3VerifySentTitle => 'Отправлено на проверку';

  @override
  String get sellerProfileV3VerifySentText =>
      'Рассмотрим в течение 24 часов и сообщим';

  @override
  String get sellerProfileV3StepIdentity => 'Подтверждение личности';

  @override
  String get sellerProfileV3StepPricing => 'Стоимость консультации';

  @override
  String get sellerProfileV3PublicLead => 'Так ваш профиль видят клиенты';

  @override
  String get sellerProfileV3PublicHiddenTitle =>
      'Клиенты пока не видят ваш профиль';

  @override
  String get sellerProfileV3PublicHiddenText =>
      'Он появится в списке специалистов после подтверждения. Ниже показано, как он будет выглядеть.';

  @override
  String sellerProfileV3Minutes(int n) {
    return '$n мин';
  }

  @override
  String get sellerProfileV3EditPersonal => 'Личные данные';

  @override
  String get sellerProfileV3FieldLastName => 'Фамилия';

  @override
  String get sellerProfileV3FieldFirstName => 'Имя';

  @override
  String get sellerProfileV3FieldMiddleName => 'Отчество';

  @override
  String get sellerProfileV3OptionalHint => 'Необязательно';

  @override
  String get sellerProfileV3LastNameRequired => 'Введите фамилию';

  @override
  String get sellerProfileV3FirstNameRequired => 'Введите имя';

  @override
  String sellerProfileV3NameShown(String name) {
    return 'В профиле: $name';
  }

  @override
  String get sellerProfileV3EmailHint => 'name@mail.uz';

  @override
  String get sellerProfileV3EmailNote => 'Email не виден клиентам.';

  @override
  String sellerProfileV3Completeness(String percent) {
    return 'Профиль заполнен на $percent';
  }

  @override
  String get sellerProfileV3CompletenessDone => 'Профиль заполнен полностью';

  @override
  String get sellerProfileV3CompletenessDoneText =>
      'Клиенты видят полный профиль.';

  @override
  String get sellerProfileV3CompletenessMissing => 'Не заполнено';

  @override
  String sellerProfileV3CompletenessGo(String item) {
    return '$item: заполнить';
  }

  @override
  String get sellerProfileV3ItemPhoto => 'Фото';

  @override
  String get sellerProfileV3ItemEmail => 'Email';

  @override
  String get sellerProfileV3ItemRegion => 'Регион';

  @override
  String get sellerProfileV3ItemLanguages => 'Языки';

  @override
  String get sellerProfileV3ItemLicense => 'Удостоверение';

  @override
  String get sellerProfileV3ItemAreas => 'Направления';

  @override
  String get sellerProfileV3ItemBio => 'О себе';

  @override
  String get sellerProfileV3Preview => 'Просмотр';

  @override
  String get sellerProfileV3PreviewDraftTitle => 'С несохранёнными изменениями';

  @override
  String get sellerProfileV3PreviewDraftText =>
      'После сохранения клиенты увидят профиль так.';

  @override
  String get sellerProfileV3PreviewBack => 'Вернуться к правке';

  @override
  String get sellerProfileV3StatNew => 'Новый';

  @override
  String get sellerProfileV3StatReviews => 'Отзывы';

  @override
  String get sellerProfileV3StatExperience => 'Опыт работы';

  @override
  String sellerProfileV3StatYears(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n года',
      many: '$n лет',
      few: '$n года',
      one: '$n год',
    );
    return '$_temp0';
  }

  @override
  String get sellerProfileV3ShowcaseTitle => 'Так вас видят клиенты';

  @override
  String get sellerProfileV3ShowcaseView => 'Открыть';

  @override
  String get sellerProfileV3VerifiedAdvocate =>
      'Адвокат, проверенный Tezkor Himoya';

  @override
  String get sellerProfileV3VerifiedLawyer =>
      'Юрист, проверенный Tezkor Himoya';

  @override
  String get sellerProfileV3StatAchievements => 'Подтверждённые достижения';

  @override
  String get sellerProfileV3BioLabel => 'Коротко для клиентов';

  @override
  String sellerProfileV3ShowcaseOrders(int count) {
    return 'Выполнено заказов: $count';
  }

  @override
  String get sellerProfileV3ShowcaseNoOrders => 'Пока нет выполненных заказов';

  @override
  String sellerProfileV3ShowcaseAchievements(int count) {
    return 'Подтверждено достижений: $count';
  }

  @override
  String get sellerProfileV3PromoTitle => 'Работайте быстрее с TH AI';

  @override
  String get sellerProfileV3PromoText =>
      'Черновики документов, разбор дела и ответы за секунды.';

  @override
  String get sellerProfileV3PromoAction => 'Выбрать';

  @override
  String get sellerProfileV3StructureRequired => 'Выберите вид формирования';

  @override
  String get sellerProfileV3OrgNameRequired => 'Укажите название формирования';

  @override
  String get sellerProfileV3ReqTitle => 'Реквизиты формирования';

  @override
  String get sellerProfileV3ReqNote =>
      'Все поля обязательны. Укажите данные как в документах формирования.';

  @override
  String get sellerProfileV3ReqInn => 'ИНН';

  @override
  String get sellerProfileV3ReqAddress => 'Юридический адрес';

  @override
  String get sellerProfileV3ReqAddressHint => 'Область, город, улица, дом';

  @override
  String get sellerProfileV3ReqDirector => 'ФИО руководителя';

  @override
  String get sellerProfileV3ReqDirectorHint => 'Фамилия, имя, отчество';

  @override
  String get sellerProfileV3ReqPhone => 'Телефон';

  @override
  String get sellerProfileV3ReqBank => 'Название банка';

  @override
  String get sellerProfileV3ReqBankHint => 'Например, Капиталбанк';

  @override
  String get sellerProfileV3ReqAccount => 'Расчётный счёт';

  @override
  String get sellerProfileV3ReqMfo => 'МФО банка';

  @override
  String sellerProfileV3ReqDigitsHint(int n) {
    return '$n цифр';
  }

  @override
  String get sellerProfileV3ReqMissing => 'Обязательное поле';

  @override
  String sellerProfileV3ReqDigits(int n) {
    return 'Должно быть $n цифр';
  }

  @override
  String get sellerProfileV3ReqPhoneFormat => 'Введите номер полностью';

  @override
  String get sellerProfileV3ReqTooShort => 'Укажите полнее';

  @override
  String get sellerProposalsTitle => 'Мои предложения услуг';

  @override
  String get sellerProposalsOne => 'Предложение';

  @override
  String get sellerProposalsEdit => 'Редактирование предложения';

  @override
  String get sellerProposalsNewTitle => 'Новая услуга';

  @override
  String get sellerProposalsNewLead =>
      'Опишите услугу полностью. Tezkor Himoya её рассмотрит. После одобрения услуга появится в каталоге.';

  @override
  String get sellerProposalsImproveTitle => 'Улучшение услуги';

  @override
  String get sellerProposalsImproveLead =>
      'Заполните только то, что меняется в услуге.';

  @override
  String get sellerProposalsKindNew => 'Новая услуга';

  @override
  String get sellerProposalsKindImprove => 'Улучшение';

  @override
  String get sellerProposalsImprove => 'Предложить улучшение';

  @override
  String get sellerProposalsStatusDraft => 'Черновик';

  @override
  String get sellerProposalsStatusSubmitted => 'На рассмотрении';

  @override
  String get sellerProposalsStatusChanges => 'Нужны правки';

  @override
  String get sellerProposalsStatusRejected => 'Отклонено';

  @override
  String get sellerProposalsStatusApproved => 'Одобрено';

  @override
  String get sellerProposalsStatusWithdrawn => 'Отозвано';

  @override
  String get sellerProposalsIntroTitle => 'Пополняем каталог услуг вместе';

  @override
  String get sellerProposalsIntroText =>
      'Предложите новую услугу или улучшите существующую. Чтобы улучшить услугу, откройте её в разделе «Мои услуги».';

  @override
  String sellerProposalsOpenCount(int open, int limit) {
    return 'Открытых предложений: $open / $limit';
  }

  @override
  String get sellerProposalsEmpty =>
      'Предложений пока нет. Предложите свою первую услугу.';

  @override
  String get sellerProposalsCreate => 'Предложить услугу';

  @override
  String get sellerProposalsEntryTitle => 'Предложить услугу';

  @override
  String get sellerProposalsEntryText =>
      'Добавьте услугу, которой нет в каталоге, или улучшите существующую';

  @override
  String get sellerProposalsNotEligibleTitle =>
      'Пока вы не можете отправлять предложения';

  @override
  String sellerProposalsWhyExperience(
    String years,
    String minLegal,
    String minAdvokat,
  ) {
    return 'Нужен подтверждённый юридический стаж не менее $minLegal лет или адвокатский стаж не менее $minAdvokat лет. Сейчас подтверждено: $years г.';
  }

  @override
  String get sellerProposalsWhyProfile =>
      'Сначала профиль должен пройти проверку.';

  @override
  String get sellerProposalsWhyInactive =>
      'Ваш аккаунт не активен. Напишите в поддержку.';

  @override
  String get sellerProposalsWhyExternal =>
      'Предложения отправляют только адвокаты и юристы, работающие на платформе.';

  @override
  String get sellerProposalsFixExperience => 'Подтвердить опыт';

  @override
  String get sellerProposalsFixLicense => 'Подтвердить лицензию';

  @override
  String get sellerProposalsFixProfile => 'Пройти проверку';

  @override
  String get sellerProposalsFixSupport => 'Написать в поддержку';

  @override
  String get sellerProposalsCardService => 'Услуга';

  @override
  String get sellerProposalsCardPrice => 'Цена и срок';

  @override
  String get sellerProposalsCardDocuments => 'Нужные документы';

  @override
  String get sellerProposalsCardTerms => 'Поисковые слова';

  @override
  String get sellerProposalsCardChecklist => 'Чек-лист';

  @override
  String get sellerProposalsCardPayout => 'План выплат';

  @override
  String get sellerProposalsCardAi => 'Помощь TH AI';

  @override
  String get sellerProposalsCardWhy => 'Изменение и причина';

  @override
  String get sellerProposalsCardDescription => 'Описание услуги';

  @override
  String get sellerProposalsCategory => 'Категория';

  @override
  String get sellerProposalsCategoryPick => 'Выберите категорию';

  @override
  String get sellerProposalsName => 'Название услуги';

  @override
  String get sellerProposalsNameHint => 'Например, проверка трудового договора';

  @override
  String get sellerProposalsDescription => 'Описание';

  @override
  String get sellerProposalsDescriptionHint =>
      'Что получит клиент и как выполняется работа';

  @override
  String get sellerProposalsPrice => 'Цена';

  @override
  String get sellerProposalsSom => 'сум';

  @override
  String get sellerProposalsPriceInvalid => 'Укажите цену';

  @override
  String get sellerProposalsDuration => 'Срок выполнения';

  @override
  String get sellerProposalsDurationInvalid => 'Укажите срок';

  @override
  String get sellerProposalsUnit => 'Единица срока';

  @override
  String get sellerProposalsUnitMinute => 'минут';

  @override
  String get sellerProposalsUnitHour => 'часов';

  @override
  String get sellerProposalsUnitDay => 'дней';

  @override
  String get sellerProposalsExecutor => 'Кто выполняет';

  @override
  String get sellerProposalsExecAdvokat => 'Только адвокат';

  @override
  String get sellerProposalsExecYurist => 'Юрист';

  @override
  String get sellerProposalsExecEither => 'Адвокат или юрист';

  @override
  String get sellerProposalsDocumentsCaption =>
      'Клиент подготовит их до заказа.';

  @override
  String get sellerProposalsDocument => 'Документ';

  @override
  String get sellerProposalsDocumentHint => 'Например, копия паспорта';

  @override
  String get sellerProposalsTermsCaption => 'Услугу найдут и по этим словам.';

  @override
  String get sellerProposalsTerm => 'Слово';

  @override
  String get sellerProposalsTermHint => 'Например, увольнение';

  @override
  String get sellerProposalsAdd => 'Добавить';

  @override
  String get sellerProposalsRemove => 'Убрать';

  @override
  String get sellerProposalsChecklistCaption =>
      'Исполнитель отмечает каждый выполненный пункт. Клиент следит за работой по этому списку.';

  @override
  String get sellerProposalsChecklistEmpty =>
      'Добавьте в чек-лист хотя бы один пункт.';

  @override
  String get sellerProposalsRequired => 'Обязательный';

  @override
  String get sellerProposalsOptional => 'Необязательный';

  @override
  String sellerProposalsClientSees(String title) {
    return 'Клиент видит: $title';
  }

  @override
  String get sellerProposalsItemAdd => 'Добавить пункт';

  @override
  String get sellerProposalsItemNew => 'Новый пункт';

  @override
  String get sellerProposalsItemEdit => 'Редактировать пункт';

  @override
  String get sellerProposalsItemLead =>
      'Один шаг, который выполняет исполнитель.';

  @override
  String get sellerProposalsItemRemove => 'Удалить пункт';

  @override
  String get sellerProposalsItemExecutor => 'Название для исполнителя';

  @override
  String get sellerProposalsItemExecutorHint => 'Например, изучение документов';

  @override
  String get sellerProposalsItemClient => 'Название для клиента';

  @override
  String get sellerProposalsItemClientHint =>
      'Например, ваши документы изучаются';

  @override
  String get sellerProposalsItemRequired => 'Обязательный пункт';

  @override
  String get sellerProposalsItemProof => 'Как подтверждается';

  @override
  String get sellerProposalsItemProofHelper =>
      'Отметка есть всегда. При необходимости можно запросить комментарий, фото или файл.';

  @override
  String get sellerProposalsItemSection => 'Этап выплаты';

  @override
  String get sellerProposalsItemSectionHelper =>
      'Когда пункты этапа выполнены, этап оплачивается.';

  @override
  String get sellerProposalsMethodCheckbox => 'Отметка';

  @override
  String get sellerProposalsMethodComment => 'Комментарий';

  @override
  String get sellerProposalsMethodImage => 'Фото';

  @override
  String get sellerProposalsMethodFile => 'Файл';

  @override
  String get sellerProposalsPayoutCaption =>
      'При принятии заказа выплачивается 40%. Остальные 60% распределите по этапам.';

  @override
  String get sellerProposalsPayoutAcceptance => 'При принятии заказа';

  @override
  String get sellerProposalsPayoutAcceptanceNote => 'Не меняется';

  @override
  String get sellerProposalsReleaseOnComplete => 'После выполнения этапа';

  @override
  String get sellerProposalsReleaseDelayed =>
      'Через 15 минут после завершения услуги';

  @override
  String get sellerProposalsPayoutOk => 'Всего 100%. План верный.';

  @override
  String sellerProposalsPayoutLeft(int n) {
    return 'Распределите ещё $n%.';
  }

  @override
  String sellerProposalsPayoutOver(int n) {
    return 'Этапы в сумме больше на $n%.';
  }

  @override
  String get sellerProposalsPayoutNoDelayed =>
      'Хотя бы один этап должен оплачиваться после завершения услуги.';

  @override
  String sellerProposalsPayoutCommission(int n) {
    return 'Этапы после завершения должны составлять не менее $n%.';
  }

  @override
  String get sellerProposalsPayoutEmpty =>
      'У каждого этапа должны быть название и процент.';

  @override
  String get sellerProposalsSectionAdd => 'Добавить этап';

  @override
  String get sellerProposalsSectionNew => 'Новый этап';

  @override
  String get sellerProposalsSectionEdit => 'Редактировать этап';

  @override
  String get sellerProposalsSectionLead =>
      'Часть работы. Когда она выполнена, выплачивается её доля.';

  @override
  String get sellerProposalsSectionRemove => 'Удалить этап';

  @override
  String get sellerProposalsSectionTitle => 'Название этапа';

  @override
  String get sellerProposalsSectionTitleHint => 'Например, иск готов';

  @override
  String get sellerProposalsSectionPercent => 'Доля';

  @override
  String sellerProposalsSectionFree(int n) {
    return 'Свободно: $n%';
  }

  @override
  String sellerProposalsSectionPercentRange(int n) {
    return 'Введите число от 1 до $n';
  }

  @override
  String get sellerProposalsSectionDelayed =>
      'Оплатить после завершения услуги';

  @override
  String sellerProposalsSectionDelayedHelper(int n) {
    return 'Деньги поступят через 15 минут после завершения услуги. Такие этапы должны составлять не менее $n%.';
  }

  @override
  String get sellerProposalsSectionFirst => 'Основная работа';

  @override
  String get sellerProposalsSectionFinal => 'Итоговый результат';

  @override
  String get sellerProposalsSectionUntitled => 'Этап без названия';

  @override
  String get sellerProposalsAi => 'Как должен помогать TH AI';

  @override
  String get sellerProposalsAiHint =>
      'Например, находить рискованные пункты в документах клиента';

  @override
  String get sellerProposalsRationale => 'Что меняется и почему';

  @override
  String get sellerProposalsRationaleHint =>
      'Например, клиенты часто забывают этот документ';

  @override
  String sellerProposalsRationaleShort(int n) {
    return 'Напишите не меньше $n символов';
  }

  @override
  String get sellerProposalsChangeDocuments => 'Изменить список документов';

  @override
  String get sellerProposalsChangeChecklist => 'Изменить чек-лист';

  @override
  String get sellerProposalsNoChanges =>
      'Внесите хотя бы одно изменение: описание, документы или чек-лист.';

  @override
  String get sellerProposalsFixFields => 'Заполните отмеченные поля.';

  @override
  String get sellerProposalsSaveDraft => 'Сохранить черновик';

  @override
  String get sellerProposalsChangesNote => 'Комментарий проверяющего';

  @override
  String get sellerProposalsRejectedNote => 'Причина отказа';

  @override
  String get sellerProposalsOutdatedTitle => 'Услуга обновилась';

  @override
  String get sellerProposalsOutdatedText =>
      'После вашего предложения услуга изменилась. Обновите предложение под новую версию услуги.';

  @override
  String get sellerProposalsRebase => 'Обновить';

  @override
  String get sellerProposalsRebased => 'Предложение обновлено под новую версию';

  @override
  String get sellerProposalsMore => 'Действия';

  @override
  String get sellerProposalsHistory => 'История';

  @override
  String get sellerProposalsEventCreated => 'Создано';

  @override
  String get sellerProposalsEventUpdated => 'Изменено';

  @override
  String get sellerProposalsEventRebased => 'Обновлено под новую версию';

  @override
  String get sellerProposalsSubmit => 'Отправить на проверку';

  @override
  String get sellerProposalsSubmitTitle => 'Отправить предложение?';

  @override
  String get sellerProposalsSubmitText =>
      'Во время проверки предложение нельзя редактировать. Результат придёт в уведомлении.';

  @override
  String get sellerProposalsSubmitted => 'Предложение отправлено на проверку';

  @override
  String get sellerProposalsWithdraw => 'Отозвать';

  @override
  String get sellerProposalsWithdrawTitle => 'Отозвать предложение?';

  @override
  String get sellerProposalsWithdrawText =>
      'Предложение закроется. Позже можно отправить новое.';

  @override
  String get sellerProposalsWithdrawn => 'Предложение отозвано';

  @override
  String get sellerProposalsErrLimit =>
      'Одновременно можно иметь до 10 открытых предложений. Дождитесь решения по одному из них или отзовите его.';

  @override
  String get sellerProposalsErrDuplicate =>
      'У вас уже есть открытое предложение по этой услуге.';

  @override
  String get sellerProposalsErrTitle =>
      'В этой категории уже есть услуга с таким названием.';

  @override
  String get sellerProposalsErrAdvokatOnly =>
      'Эту услугу выполняет только адвокат.';

  @override
  String get sellerProposalsErrOutdated =>
      'Услуга обновилась. Обновите предложение и попробуйте снова.';

  @override
  String get sellerProposalsErrSeller =>
      'Предложения отправляют только адвокаты и юристы.';

  @override
  String get sellerProposalsErrConflict =>
      'Предложение тем временем изменилось. Потяните страницу вниз, чтобы обновить.';

  @override
  String sellerProposalsCheckBy(String methods) {
    return 'Подтверждение: $methods';
  }

  @override
  String sellerProposalsStageOf(String name) {
    return 'Этап: $name';
  }

  @override
  String get sellerProposalsAuthorTitle => 'Доля автора';

  @override
  String get sellerProposalsAuthorService => 'Ваша услуга';

  @override
  String sellerProposalsAuthorActive(String percent) {
    return 'Доля активна: $percent% с каждой продажи';
  }

  @override
  String get sellerProposalsAuthorReady =>
      'Условия выполнены. Долю включит Tezkor Himoya.';

  @override
  String sellerProposalsAuthorWaiting(String percent) {
    return 'Когда условия выполнятся, вы получите $percent% с каждой продажи';
  }

  @override
  String sellerProposalsAuthorSellers(int n, int need) {
    return 'Юристов включили услугу: $n / $need';
  }

  @override
  String sellerProposalsAuthorSales(int n, int need) {
    return 'Продажи: $n / $need';
  }

  @override
  String get sellerProposalsAddTitle => 'Добавить услугу';

  @override
  String get sellerProposalsAddCatalog => 'Выбрать из каталога';

  @override
  String get sellerProposalsAddCatalogText =>
      'Добавьте готовую услугу и укажите цену';

  @override
  String get sellerProposalsAddOwn => 'Создать свою услугу';

  @override
  String get sellerProposalsAddOwnText =>
      'Составьте услугу, которой нет в каталоге. После одобрения она появится в каталоге, а когда её продают коллеги, вы получаете долю автора.';

  @override
  String sellerProposalsFixIn(String fields) {
    return 'Исправьте: $fields.';
  }

  @override
  String sellerProposalsPriceMax(String max) {
    return 'Цена не больше $max сум';
  }

  @override
  String sellerProposalsDurationMax(int n) {
    return 'В этой единице не больше $n';
  }

  @override
  String sellerProposalsSectionNoItems(String names) {
    return 'К этапу $names не привязан ни один пункт. В каждом этапе нужен хотя бы один пункт.';
  }

  @override
  String get sellerProposalsSectionNoItemsShort => 'Нет пунктов';

  @override
  String sellerProposalsSectionItems(int n) {
    return 'Пунктов: $n';
  }

  @override
  String get sellerProposalsItemPickSection => 'Выберите этап';

  @override
  String get sellerProposalsItemFix => 'Откройте пункт и исправьте';

  @override
  String get sellerProposalsCategoryInactive =>
      'Эта категория сейчас неактивна. Выберите другую.';

  @override
  String sellerProposalsListMax(int n) {
    return 'Можно добавить не больше $n';
  }

  @override
  String get sellerProposalsBenefitsTitle => 'Что это вам даёт';

  @override
  String get sellerProposalsBenefitCatalogTitle => 'Ваша услуга в каталоге';

  @override
  String get sellerProposalsBenefitCatalogText =>
      'После одобрения услуга появится в каталоге Tezkor Himoya и сама включится в «Моих услугах». Клиенты покупают её у вас.';

  @override
  String get sellerProposalsBenefitShareTitle => 'Доля автора';

  @override
  String sellerProposalsBenefitShareText(String percent) {
    return 'Если коллеги тоже продают эту услугу, с каждого заказа $percent% получаете вы.';
  }

  @override
  String get sellerProposalsBenefitShareTextPlain =>
      'Если коллеги тоже продают эту услугу, с каждого заказа долю получаете вы.';

  @override
  String get sellerProposalsBenefitStartTitle => 'Когда начинается доля';

  @override
  String sellerProposalsBenefitStartText(int sellers, int sales) {
    return 'Когда услугу включат не меньше $sellers коллег и её купят $sales клиентов. Ход видно в разделе «Мои предложения услуг».';
  }

  @override
  String get sellerProposalsBenefitStartTextPlain =>
      'Когда услугу включат достаточно коллег и её купят клиенты. Ход видно в разделе «Мои предложения услуг».';

  @override
  String get sellerServicesCfgLimitsTitle => 'Ценовые границы';

  @override
  String get sellerServicesCfgLimitsLead =>
      'Суммы и статус требований рассчитывает Tezkor Himoya.';

  @override
  String sellerServicesCfgLimitsRange(String min, String max) {
    return '$min – $max';
  }

  @override
  String sellerServicesCfgLimitsUpTo(String max) {
    return 'до $max';
  }

  @override
  String sellerServicesCfgLimitsFrom(String min) {
    return 'от $min';
  }

  @override
  String get sellerServicesCfgLimitsMin => 'Самая низкая цена (50%)';

  @override
  String get sellerServicesCfgLimitsMine => 'Системная цена';

  @override
  String get sellerServicesCfgLimitsService => 'Если выполнить все требования';

  @override
  String get sellerServicesCfgLimitsRecommended => 'Рекомендуемая цена';

  @override
  String get sellerServicesCfgLimitsNoMin => 'Не ограничена';

  @override
  String get sellerServicesCfgLimitsNoMax => 'Пока не задана';

  @override
  String sellerServicesCfgLimitsDiscount(String pct) {
    return 'Можно поставить не более чем на $pct% дешевле системной цены.';
  }

  @override
  String get sellerServicesCfgLimitsNoBelow =>
      'Ниже системной цены ставить нельзя.';

  @override
  String sellerServicesCfgLimitsGrowth(String pct) {
    return 'Выполните требования, и системная цена вырастет ещё до $pct%.';
  }

  @override
  String sellerServicesCfgLimitsUnlock(String max) {
    return 'Цену можно поднять до $max';
  }

  @override
  String get sellerServicesCfgLimitsReqTitle =>
      'Требования для более высокой цены';

  @override
  String sellerServicesCfgLimitsReqCount(int met, int total) {
    return 'Выполнено $met из $total';
  }

  @override
  String get sellerServicesCfgLimitsReqMet => 'Выполнено';

  @override
  String get sellerServicesCfgLimitsReqUnmet => 'Не выполнено';

  @override
  String get sellerServicesCfgLimitsReqUnknown => 'Статус не рассчитан';

  @override
  String get sellerServicesCfgLimitsNow => 'Сейчас';

  @override
  String get sellerServicesCfgLimitsNeed => 'Нужно';

  @override
  String get sellerServicesCfgLimitsNoCurrent => 'ещё не рассчитано';

  @override
  String get sellerServicesCfgLimitsYes => 'Да';

  @override
  String get sellerServicesCfgLimitsNo => 'Нет';

  @override
  String sellerServicesCfgLimitsYears(String n) {
    return '$n г.';
  }

  @override
  String get sellerServicesCfgLimitsAnyOf =>
      'Достаточно выполнить любой из вариантов:';

  @override
  String sellerServicesCfgLimitsAlt(int n) {
    return 'Вариант $n';
  }

  @override
  String sellerServicesCfgLimitsProgress(String n) {
    return '$n%';
  }

  @override
  String get sellerServicesCfgReqVerified => 'Подтверждённый профиль';

  @override
  String get sellerServicesCfgReqExperience => 'Опыт работы';

  @override
  String get sellerServicesCfgReqLawyerExperience => 'Юридический опыт';

  @override
  String get sellerServicesCfgReqSectorExperience => 'Опыт в отрасли';

  @override
  String get sellerServicesCfgReqPerformance => 'Результаты работы';

  @override
  String get sellerServicesCfgReqClientRating => 'Оценка клиентов';

  @override
  String get sellerServicesCfgReqRating => 'Рейтинг';

  @override
  String get sellerServicesCfgReqOrders => 'Выполненные заказы';

  @override
  String get sellerServicesCfgReqOther => 'Другой критерий';

  @override
  String get sellerServicesCfgFieldWins => 'Победы';

  @override
  String get sellerServicesCfgFieldSuccessRate => 'Успешность, %';

  @override
  String get sellerServicesCfgFieldTotalCases => 'Всего дел';

  @override
  String get sellerServicesCfgFieldReviews => 'Отзывы';

  @override
  String get sellerServicesCfgFieldYears => 'Годы';

  @override
  String get sellerServicesCfgFieldPartialWins => 'Частичные победы';

  @override
  String get sellerServicesCfgFieldOrders => 'Заказы';

  @override
  String get sellerServicesCfgFieldOther => 'Другой показатель';

  @override
  String get sellerServicesCfgExplanationTitle => 'Пояснение к цене';

  @override
  String get sellerServicesCfgExplanationHint =>
      'Пояснение Tezkor Himoya при последнем сохранении';

  @override
  String get sellerServicesCfgNegTitle => 'Разрешить торг по цене';

  @override
  String get sellerServicesCfgNegHint =>
      'Если включить, клиент сможет предложить цену ниже до оплаты. Предложение действует 24 часа.';

  @override
  String sellerServicesCfgNegMin(String price) {
    return 'Минимальная цена в торге: $price';
  }

  @override
  String sellerServicesCfgNegRange(String max) {
    return 'Согласованная цена не превысит системную ($max).';
  }

  @override
  String get sellerServicesCfgNegRangeNoMax =>
      'Согласованная цена не превысит системную.';

  @override
  String get sellerServicesCfgNegActiveOnly =>
      'Работает только для активной услуги.';

  @override
  String get sellerServicesCfgNegUnknown =>
      'Текущий выбор неизвестен. При сохранении запишется этот.';

  @override
  String get sellerServicesCfgNegOn => 'Торг по цене включён';

  @override
  String get sellerServicesCfgRulesTitle => 'Дополнительные правила';

  @override
  String get sellerServicesCfgRulesLead =>
      'Отметьте разрешённые Tezkor Himoya правила, которые хотите добавить к услуге. Клиент увидит их с пометкой «Собственное правило адвоката».';

  @override
  String sellerServicesCfgRulesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Выбрано $count',
      many: 'Выбрано $count',
      few: 'Выбрано $count',
      one: 'Выбрано $count',
    );
    return '$_temp0';
  }

  @override
  String get sellerServicesCfgRulesRead => 'Прочитать текст правила';

  @override
  String get sellerServicesCfgRulesUntitled => 'Правило без названия';

  @override
  String get sellerServicesCfgRulesNotSelectable =>
      'Одно из выбранных правил нельзя добавить к этой услуге. Список обновлён. Выберите правила заново и сохраните.';

  @override
  String sellerServicesCfgRulesNotSelectableNamed(String list) {
    return 'Эти правила нельзя добавить к услуге: $list. Список обновлён. Выберите заново и сохраните.';
  }

  @override
  String sellerServicesCfgGateTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count правила не принято',
      many: '$count правил не принято',
      few: '$count правила не приняты',
      one: '$count правило не принято',
    );
    return '$_temp0';
  }

  @override
  String get sellerServicesCfgGateText =>
      'Пока вы их не примете, услугу нельзя включить.';

  @override
  String get sellerServicesCfgGateAction => 'Просмотреть';

  @override
  String get sellerServicesCfgGateError =>
      'Не удалось загрузить статус правил. Он будет проверен при включении услуги.';

  @override
  String get sellerServicesCfgReviewLead =>
      'Каждый исполнитель принимает правила сам. Пока новая версия не принята, услуги нельзя включить.';

  @override
  String get sellerServicesCfgReviewDoneText =>
      'Ранее активные услуги восстановятся сами.';

  @override
  String sellerServicesCfgReviewDevice(String device) {
    return 'Принятие запишется с именем устройства: $device';
  }

  @override
  String get sellerServicesCfgOwnerRulesNote =>
      'Участник должен сам принять новые правила услуг. Пока он их не примет, услугу нельзя включить.';

  @override
  String get sellerServicesCfgSearchHint => 'Поиск по моим услугам';

  @override
  String get sellerServicesCfgCardCatalogPrice => 'Цена каталога';

  @override
  String sellerServicesCfgCardModifiers(String list) {
    return 'Влияет на цену: $list';
  }

  @override
  String get sellerServicesCfgModRegion => 'Регион';

  @override
  String get sellerServicesCfgModExperience => 'Опыт';

  @override
  String get sellerServicesCfgModSellerPremium => 'Высокие результаты';

  @override
  String get sellerServicesCfgModRatingPremium => 'Высокий рейтинг';

  @override
  String get sellerServicesCfgModSectorPremium => 'Опыт в отрасли';

  @override
  String get sellerServicesCfgModReferral => 'Скидка по приглашению';

  @override
  String get sellerServicesCfgModDiscount => 'Скидка';

  @override
  String get sellerServicesCfgTermsTitle => 'Обещание клиенту';

  @override
  String get sellerServicesCfgTermsLead =>
      'Эти условия клиент видит на странице услуги.';

  @override
  String get sellerServicesCfgTermsDuration => 'Срок выполнения';

  @override
  String sellerServicesCfgTermsMinutes(String n) {
    return '$n мин';
  }

  @override
  String sellerServicesCfgTermsHours(String n) {
    return '$n ч';
  }

  @override
  String sellerServicesCfgTermsDays(String n) {
    return '$n дн.';
  }

  @override
  String sellerServicesCfgTermsBusinessDays(String n) {
    return '$n раб. дн.';
  }

  @override
  String sellerServicesCfgTermsWeeks(String n) {
    return '$n нед.';
  }

  @override
  String sellerServicesCfgTermsMonths(String n) {
    return '$n мес.';
  }

  @override
  String get sellerServicesCfgTermsStartAccept => 'с начала работы';

  @override
  String get sellerServicesCfgTermsStartPayment => 'после оплаты';

  @override
  String get sellerServicesCfgTermsBusinessNote =>
      'Считаются только рабочие дни.';

  @override
  String get sellerServicesCfgTermsGuarantees => 'Гарантии';

  @override
  String get sellerServicesCfgTermsChecklist => 'Что будет сделано';

  @override
  String get sellerServicesCfgTermsRequired => 'обязательно';

  @override
  String get sellerServicesCfgTermsRules => 'Правила для исполнителя';

  @override
  String get sellerServicesCfgTermsRulesLead =>
      'Вы выполняете услугу по этим правилам.';

  @override
  String get sellerServicesCfgPreviewTitle => 'Как это увидит клиент';

  @override
  String get sellerServicesCfgPreviewLead =>
      'Так выглядит карточка услуги в вашем профиле. Цена и описание ещё не сохранены.';

  @override
  String get sellerServicesCfgPreviewOrder => 'Заказать';

  @override
  String get sellerServicesCfgPreviewNoPrice => 'Цена по договорённости';

  @override
  String get sellerServicesCfgSystemPrice => 'Системная цена';

  @override
  String get sellerServicesCfgFloorPrice => 'Самая низкая цена (50%)';

  @override
  String sellerServicesCfgSystemPriceValue(String price) {
    return 'Системная цена: $price';
  }

  @override
  String get sellerServicesCfgPriceLead =>
      'Цену считает система. Вы можете только снизить её.';

  @override
  String sellerServicesCfgUseSystemPrice(String price) {
    return 'Поставить системную цену: $price';
  }

  @override
  String sellerServicesCfgPriceAboveSystem(String max) {
    return 'Нельзя поставить цену выше системной. Системная цена: $max.';
  }

  @override
  String get sellerServicesCfgPriceAboveSystemNoValue =>
      'Нельзя поставить цену выше системной.';

  @override
  String sellerServicesCfgPriceBelowFloor(String min) {
    return 'Нельзя поставить цену ниже 50% системной. Самая низкая цена: $min.';
  }

  @override
  String get sellerServicesCfgPriceBelowFloorNoValue =>
      'Нельзя поставить цену ниже 50% системной.';

  @override
  String get sellerServicesCfgGrowthTitle => 'Как поднять цену';

  @override
  String sellerServicesCfgGrowthUpTo(String price) {
    return 'Выполните всё, и системная цена станет $price.';
  }

  @override
  String sellerServicesCfgGrowthCurrent(String pct) {
    return 'Выполненные требования уже подняли цену на $pct%.';
  }

  @override
  String sellerServicesCfgGrowthPlus(String pct) {
    return '+$pct%';
  }

  @override
  String sellerServicesCfgBandLine(String max, String min) {
    return 'Системная цена: $max. Самая низкая цена (50%): $min.';
  }

  @override
  String get sellerServicesV3Title => 'Мои услуги';

  @override
  String sellerServicesV3Count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count услуги',
      many: '$count услуг',
      few: '$count услуги',
      one: '$count услуга',
    );
    return '$_temp0';
  }

  @override
  String sellerServicesV3VisibleCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'клиенты видят $count',
      zero: 'клиенты пока не видят ни одной',
    );
    return '$_temp0';
  }

  @override
  String get sellerServicesV3AllVisible => 'клиенты видят все';

  @override
  String get sellerServicesV3GroupHidden => 'Клиенты не видят';

  @override
  String get sellerServicesV3GroupVisible => 'Клиенты видят';

  @override
  String get sellerServicesV3GroupPaused => 'На паузе';

  @override
  String get sellerServicesV3EmptyTitle => 'Вы ещё не добавили услуги';

  @override
  String get sellerServicesV3EmptyText =>
      'Выберите услугу в каталоге и укажите цену. Тогда клиенты смогут заказать её у вас.';

  @override
  String get sellerServicesV3NoPrice => 'Цена не указана';

  @override
  String sellerServicesV3Promoted(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Вверху списка · ещё $days дня',
      many: 'Вверху списка · ещё $days дней',
      few: 'Вверху списка · ещё $days дня',
      one: 'Вверху списка · ещё $days день',
      zero: 'Вверху списка',
    );
    return '$_temp0';
  }

  @override
  String get sellerServicesV3RulesTitle => 'Новые правила не приняты';

  @override
  String get sellerServicesV3RulesText =>
      'Пока вы их не примете, клиенты не видят услугу.';

  @override
  String get sellerServicesV3RulesSoonText =>
      'Если их не принять, клиенты могут перестать видеть услугу.';

  @override
  String get sellerServicesV3RulesFix => 'Посмотреть и принять правила';

  @override
  String get sellerServicesV3PriceText => 'Без цены клиенты не видят услугу.';

  @override
  String get sellerServicesV3PriceCatalogText =>
      'В каталоге у этой услуги пока нет цены. Когда цена появится, клиенты её увидят.';

  @override
  String get sellerServicesV3PriceFix => 'Указать цену';

  @override
  String get sellerServicesV3InactiveTitle => 'Не активна';

  @override
  String get sellerServicesV3Activate => 'Включить';

  @override
  String get sellerServicesV3CatalogOffTitle => 'Остановлена в каталоге';

  @override
  String get sellerServicesV3CatalogOffText =>
      'Tezkor Himoya временно остановил эту услугу. Изменить её нельзя.';

  @override
  String get sellerServicesV3UnverifiedTitle => 'Профиль не подтверждён';

  @override
  String get sellerServicesV3UnverifiedText =>
      'После подтверждения клиенты увидят услугу.';

  @override
  String get sellerServicesV3OtherTitle => 'Пока не видна клиентам';

  @override
  String get sellerServicesV3OtherText =>
      'Чтобы узнать причину, напишите в поддержку.';

  @override
  String get sellerServicesV3Support => 'Написать в поддержку';

  @override
  String get sellerServicesV3VerifyTitle => 'Ваш профиль ещё не подтверждён';

  @override
  String get sellerServicesV3VerifyText =>
      'После подтверждения клиенты увидят ваши услуги.';

  @override
  String get sellerServicesV3VerifyAction => 'Пройти проверку';

  @override
  String get sellerServicesV3ActionPause => 'Поставить на паузу';

  @override
  String get sellerServicesV3ActionHide => 'Сделать неактивной';

  @override
  String get sellerServicesV3RemovePromo =>
      'Эта услуга сейчас вверху списка. При удалении оставшиеся дни не вернутся.';

  @override
  String get sellerServicesV3StatusActiveHint =>
      'Клиенты видят услугу и могут заказать';

  @override
  String get sellerServicesV3StatusPausedHint => 'Временно без новых заказов';

  @override
  String get sellerServicesV3StatusInactiveHint => 'Клиенты не видят услугу';

  @override
  String get sellerServicesV3ErrRules => 'Сначала примите правила услуги.';

  @override
  String get sellerServicesV3SavedRulesPending =>
      'Услуга сохранена, но не включена: правила ещё не приняты.';

  @override
  String get sellerServicesV3ConfigSaveFailed =>
      'Услуга сохранена, но настройка показа клиентам не записалась. Откройте услугу и сохраните снова.';

  @override
  String get sellerServicesV3ConfigOffFailed =>
      'Статус сохранён, но клиенты ещё могут видеть услугу. Попробуйте ещё раз чуть позже.';

  @override
  String get sellerServicesV3Close => 'Закрыть';

  @override
  String get sellerServicesV3RulesSheetTitle => 'Правила услуги';

  @override
  String get sellerServicesV3RulesLead =>
      'Чтобы включить услугу, прочитайте каждое правило и нажмите «Принимаю».';

  @override
  String sellerServicesV3RulesPending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Нужно принять $count правила',
      many: 'Нужно принять $count правил',
      few: 'Нужно принять $count правила',
      one: 'Нужно принять $count правило',
    );
    return '$_temp0';
  }

  @override
  String get sellerServicesV3RulesPendingText =>
      'Прочитайте каждое. Принятие записывается с датой и устройством.';

  @override
  String get sellerServicesV3RulesDone => 'Все правила приняты';

  @override
  String get sellerServicesV3RulesDoneText => 'Теперь услугу можно включить.';

  @override
  String get sellerServicesV3RulesEmpty =>
      'Сейчас нет правил, которые нужно принять.';

  @override
  String sellerServicesV3RuleVersion(String version) {
    return 'Версия $version';
  }

  @override
  String sellerServicesV3RuleSince(String date) {
    return 'Действует с $date';
  }

  @override
  String sellerServicesV3RuleFrom(String date) {
    return 'Вступает в силу $date';
  }

  @override
  String get sellerServicesV3RuleScopeService => 'Для этой услуги';

  @override
  String get sellerServicesV3RuleScopeCategory => 'Для категории услуг';

  @override
  String get sellerServicesV3RuleScopeGlobal => 'Для всех услуг';

  @override
  String get sellerServicesV3RuleAccepted => 'Принято';

  @override
  String sellerServicesV3RuleAcceptedAt(String date) {
    return 'Принято $date';
  }

  @override
  String get sellerServicesV3RuleAccept => 'Принимаю';

  @override
  String get sellerServicesV3RuleShow => 'Показать текст';

  @override
  String get sellerServicesV3RuleHide => 'Скрыть текст';

  @override
  String get sellerServicesV3RuleNoBody => 'Текст правила не указан.';

  @override
  String get sellerServicesV3RuleAcceptFailed =>
      'Не удалось принять. Попробуйте ещё раз.';

  @override
  String get sellerServicesV3RulesReady => 'Готово';

  @override
  String get sellerServicesV3CatalogLead =>
      'Выберите в каталоге услугу, которую оказываете.';

  @override
  String get sellerServicesV3SearchEmpty => 'Такой услуги не нашлось.';

  @override
  String get sellerServicesV3LockTitle => 'Услуги откроются после проверки';

  @override
  String get sellerServicesV3LockText =>
      'Когда аккаунт подтвердят, вы добавите услуги и цены. После этого клиенты смогут оформлять у вас заказы.';

  @override
  String get sellerServicesV3AcceptAllTitle => 'Приём заказов';

  @override
  String get sellerServicesV3AcceptAllOn =>
      'Вам приходят новые заказы и срочные запросы.';

  @override
  String get sellerServicesV3AcceptAllOff =>
      'Включена пауза. Новые заказы и срочные запросы не приходят.';

  @override
  String get sellerServicesV3AcceptAllSavedOn => 'Приём заказов включён';

  @override
  String get sellerServicesV3AcceptAllSavedOff =>
      'Пауза включена. Новых заказов не будет.';

  @override
  String get sellerServicesV3PriceTitle => 'Цена';

  @override
  String get sellerServicesV3PriceOwn => 'Ваша цена';

  @override
  String get sellerServicesV3PriceClientPays => 'Клиент платит';

  @override
  String get sellerServicesV3PriceCatalogOwn =>
      'Вы не указали цену. Клиенты видят цену каталога.';

  @override
  String get sellerServicesV3PriceChange => 'Изменить цену';

  @override
  String get sellerServicesV3RulesRow => 'Правила услуги';

  @override
  String get sellerServicesV3RulesView => 'Посмотреть правила';

  @override
  String get sellerServicesV3StateRules => 'Правила не приняты';

  @override
  String get sellerServicesV3LockRules =>
      'Чтобы включить услугу, сначала примите правила.';

  @override
  String get sellerServicesV3LockPrice =>
      'Чтобы включить услугу, сначала укажите цену.';

  @override
  String get sellerServicesV3FilterEmpty => 'Нет услуг с этим статусом';

  @override
  String get sellerServicesV3Chats => 'Чаты по этой услуге';

  @override
  String get sellerServicesV3ChatClient => 'Клиент';

  @override
  String get sellerServicesV3StatusTitle => 'Статус';

  @override
  String get sellerServicesV3PageTitle => 'Услуга';

  @override
  String get sellerServicesV3RulesViewText => 'Требования к этой услуге';

  @override
  String get sellerServicesV3PlanText => 'Когда и сколько вам перечисляют';

  @override
  String get sellerServicesV3HistoryText => 'Изменения в услуге';

  @override
  String get sellerServicesV3ImproveText => 'Напишите, как улучшить услугу';

  @override
  String get sellerServicesV3RemoveRow => 'Удалить услугу';

  @override
  String sellerServicesV3PriceRange(String max, String min) {
    return 'Цена системы $max. Её можно снизить до $min.';
  }

  @override
  String sellerServicesV3PriceMax(String max) {
    return 'Цена системы $max. Выше поставить нельзя.';
  }

  @override
  String get sellerServicesV3PriceUseMax => 'Поставить цену системы';

  @override
  String get sellerServicesV3TourTitle => 'Расскажу про ваши услуги';

  @override
  String get sellerServicesV3TourText =>
      'Клиенты заказывают у вас именно эти услуги. За минуту покажу, где что находится.';

  @override
  String get sellerServicesV3TourAccept =>
      'Этот переключатель для всего аккаунта. Если вы заняты или отдыхаете, выключите его: новые заказы и срочные запросы приходить не будут.';

  @override
  String get sellerServicesV3TourTabs =>
      'Услуги разделены по статусу. Услуги во вкладках «Цена не указана» и «Правила не приняты» клиенты пока не видят. Начните с них.';

  @override
  String get sellerServicesV3TourRow =>
      'Нажмите на услугу. Там цена, статус и чаты с клиентами по этой услуге.';

  @override
  String get sellerServicesV3TourAdd =>
      'Новую услугу добавляйте этой кнопкой. Выберите её в каталоге и укажите цену.';

  @override
  String get sellerServicesV3CatalogPickArea => 'В какой сфере услуга?';

  @override
  String sellerServicesV3CatalogCount(int count) {
    return 'Услуг: $count';
  }

  @override
  String get sellerServicesV3CatalogAdd => 'Добавить услугу';

  @override
  String get sellerServicesV3CatalogInList =>
      'Эта услуга уже есть в «Мои услуги»';

  @override
  String get sellerServicesV3CatalogDocs => 'Нужные документы';

  @override
  String get sellerServicesV3CatalogNoDocs => 'Документы не нужны';

  @override
  String get sellerServicesV3CatalogAbout => 'Об услуге';

  @override
  String get sellerServicesV3CatalogTerm => 'Срок выполнения';

  @override
  String sellerServicesV3CatalogTermDays(String days) {
    return '$days дн.';
  }

  @override
  String get sellerServicesV3CatalogFormat => 'Как оказывается';

  @override
  String get sellerServicesV3CatalogOnline => 'Онлайн';

  @override
  String get sellerServicesV3CatalogOffline => 'Очно';

  @override
  String get sellerServicesV3CatalogHybrid => 'Онлайн и очно';

  @override
  String get sellerServicesV3CatalogWho => 'Кто оказывает';

  @override
  String get sellerServicesV3CatalogPrice => 'Цена';

  @override
  String get sellerStatsTitle => 'Мои результаты';

  @override
  String get sellerStatsClients => 'Клиенты';

  @override
  String get sellerStatsOrders => 'Заказы';

  @override
  String get sellerStatsRating => 'Рейтинг';

  @override
  String get sellerStatsRatingNew => 'Новый';

  @override
  String sellerStatsClientsA11y(String count, int added) {
    return 'Клиенты: $count. Новых за последние 8 недель: $added';
  }

  @override
  String sellerStatsOrdersA11y(String count, int recent) {
    return 'Заказы: $count. За последние 8 недель: $recent';
  }

  @override
  String sellerStatsRatingA11y(String rating, int reviews) {
    return 'Рейтинг: $rating. Оценок: $reviews';
  }

  @override
  String get sellerStatsRatingNewA11y => 'Рейтинг: пока без оценок';

  @override
  String get sellerStatsRatingUnknownA11y => 'Рейтинг: пока нет данных';

  @override
  String sellerStatsPageClientsRecent(int count) {
    return 'Новых клиентов за 8 недель: $count';
  }

  @override
  String sellerStatsPageOrdersRecent(int count) {
    return 'Заказов за 8 недель: $count';
  }

  @override
  String get sellerStatsPageWeeksAgo => '8 недель назад';

  @override
  String get sellerStatsPageThisWeek => 'Эта неделя';

  @override
  String get sellerStatsPageClientsList => 'Ваши клиенты';

  @override
  String get sellerStatsPageOrdersList => 'Ваши заказы';

  @override
  String sellerStatsPageClientOrders(int count) {
    return 'Заказов: $count';
  }

  @override
  String sellerStatsPageClientLast(String date) {
    return 'Последний: $date';
  }

  @override
  String get sellerStatsPageClientNoName => 'Клиент';

  @override
  String get sellerStatsPageClientsEmptyTitle => 'Клиентов пока нет';

  @override
  String get sellerStatsPageClientsEmptyText =>
      'Клиенты появятся здесь после первого принятого заказа.';

  @override
  String get sellerStatsPageOrdersEmptyTitle => 'Заказов пока нет';

  @override
  String get sellerStatsPageOrdersEmptyText =>
      'Здесь появятся принятые и оплаченные заказы.';

  @override
  String get sellerStatsPageRatingNote =>
      'Рейтинг рассчитывает Tezkor Himoya: по оценкам клиентов, завершённым работам, скорости ответа и подтверждённому опыту.';

  @override
  String get sellerStatsPageRatingNewNote =>
      'Рейтинг появится здесь, когда клиенты начнут оценивать вашу работу.';

  @override
  String sellerStatsPageCappedNote(int count) {
    return 'В списке последние заказы: $count';
  }

  @override
  String get sellerStatsPageLocked =>
      'Результаты откроются после подтверждения аккаунта.';

  @override
  String sellerStatsPageOpenA11y(String title) {
    return '$title: подробнее';
  }

  @override
  String get sellerStatsBreakdownTitle => 'Из чего складывается рейтинг';

  @override
  String get sellerStatsBreakdownLead =>
      'Рейтинг считается только по реальным оплаченным и завершённым услугам. Подтянете слабые факторы — подниметесь в списке.';

  @override
  String get sellerStatsFactorClientReviews => 'Оценки клиентов';

  @override
  String get sellerStatsFactorCompletion => 'Завершённые заказы';

  @override
  String get sellerStatsFactorAcceptance => 'Доля принятых';

  @override
  String get sellerStatsFactorResponse => 'Скорость ответа';

  @override
  String get sellerStatsFactorExperience => 'Подтверждённый опыт';

  @override
  String get sellerStatsFactorAchievements => 'Подтверждённые достижения';

  @override
  String get sellerStatsFactorSla => 'Соблюдение сроков';

  @override
  String get sellerStatsFactorComplaints => 'Обоснованные жалобы';

  @override
  String get sellerStatsFactorCancellations => 'Отмены и неответы';

  @override
  String get sellerStatsFactorOther => 'Другой фактор';

  @override
  String get sellerStatsHintClientReviews =>
      'Оценки клиентов после оплаченных услуг';

  @override
  String get sellerStatsHintCompletion => 'Сколько начатых заказов завершено';

  @override
  String get sellerStatsHintAcceptance =>
      'Сколько присланных заказов вы приняли';

  @override
  String get sellerStatsHintResponse =>
      'Как быстро вы отвечаете на новый заказ';

  @override
  String get sellerStatsHintExperience =>
      'Опыт по категориям, подтверждённый колл-центром';

  @override
  String get sellerStatsHintAchievements =>
      'Полные и частичные победы, подтверждённые колл-центром';

  @override
  String sellerStatsWeight(String percent) {
    return 'вес $percent';
  }

  @override
  String sellerStatsFactorA11y(String factor, int score) {
    return '$factor: $score из 100';
  }

  @override
  String get sellerStatsColdStart =>
      'Пока оценок мало, доля «Оценок клиентов» считается по другим факторам. Выполняйте первые заказы вовремя и качественно.';

  @override
  String get sellerStatsPenalties => 'Штрафы';

  @override
  String get sellerStatsNoPenalties =>
      'Штрафов нет. Обоснованных жалоб и возвратов не было.';

  @override
  String sellerStatsPenComplaints(int count) {
    return 'Обоснованные жалобы: $count';
  }

  @override
  String sellerStatsPenRefunds(int count) {
    return 'Возвраты денег: $count';
  }

  @override
  String sellerStatsPenPointsA11y(String points) {
    return 'снято баллов: $points';
  }

  @override
  String get sellerStatsFactsTitle => 'Показатели';

  @override
  String get sellerStatsRanking => 'Балл для места в списке';

  @override
  String get sellerStatsRankingNote =>
      'От этого балла зависит ваше место в списке специалистов';

  @override
  String get sellerStatsCompleted => 'Завершённые заказы';

  @override
  String sellerStatsCompletedValue(int done, int total) {
    return '$done / $total';
  }

  @override
  String get sellerStatsCompletedNote => 'Сколько закрытых заказов завершено';

  @override
  String get sellerStatsResponse => 'Среднее время ответа';

  @override
  String sellerStatsMinutes(int count) {
    return '$count мин';
  }

  @override
  String sellerStatsHours(String hours) {
    return '$hours ч';
  }

  @override
  String get sellerStatsExperience => 'Подтверждённый опыт';

  @override
  String sellerStatsYears(String years) {
    return '$years г.';
  }

  @override
  String get sellerStatsNoExperience => 'Пока не подтверждён';

  @override
  String sellerStatsCalculatedAt(String date) {
    return 'Рассчитан: $date';
  }

  @override
  String sellerStatsPolicy(String version) {
    return 'Правила рейтинга v$version';
  }

  @override
  String sellerStatsStarsRowA11y(int stars, int count) {
    return '$stars из 5: оценок $count';
  }

  @override
  String get sellerStatsReply => 'Ваш ответ';

  @override
  String get sellerStatsOverview => 'Обзор';

  @override
  String get sellerStatsTotalOrders => 'Всего заказов';

  @override
  String sellerStatsTotalRecent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+$count за 8 недель',
    );
    return '$_temp0';
  }

  @override
  String get sellerStatsStageNew => 'Новые';

  @override
  String get sellerStatsStageActive => 'В работе';

  @override
  String get sellerStatsStageDone => 'Завершены';

  @override
  String get sellerStatsStageCancelled => 'Отменены';

  @override
  String get sellerStatsExpected => 'Ожидаемая сумма';

  @override
  String sellerStatsExpectedNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'из $count заказов в работе',
      one: 'из $count заказа в работе',
    );
    return '$_temp0';
  }

  @override
  String get sellerStatsCollected => 'Собранная сумма';

  @override
  String sellerStatsCollectedNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'из $count завершённых заказов',
      one: 'из $count завершённого заказа',
    );
    return '$_temp0';
  }

  @override
  String sellerStatsCollectedShare(int percent) {
    return 'Собрано $percent%';
  }

  @override
  String sellerStatsFreshSum(String sum) {
    return 'Ещё $sum в новых заказах';
  }

  @override
  String get sellerStatsMonthly => 'Доход по месяцам';

  @override
  String get sellerStatsMonthlyNote => 'По завершённым заказам';

  @override
  String get sellerStatsWeekly => 'Заказы по неделям';

  @override
  String get sellerStatsAverage => 'Средний заказ';

  @override
  String get sellerStatsDoneRate => 'Выполнение';

  @override
  String get sellerStatsEmptyChart => 'Пока нет данных';

  @override
  String get sellerStatsMoneyNote =>
      'Суммы — цена заказа, оплаченная клиентом. Деньги к выплате — в «Расчётах».';

  @override
  String get sellerStatsEarned => 'Доход';

  @override
  String get sellerStatsDone => 'Выполнено';

  @override
  String get sellerStatsResponseShort => 'Время ответа';

  @override
  String sellerStatsMinShort(int n) {
    return '$n мин';
  }

  @override
  String sellerStatsHourShort(String h) {
    return '$h ч';
  }

  @override
  String sellerStatsEarnedA11y(String sum) {
    return 'Доход: $sum. По завершённым заказам';
  }

  @override
  String sellerStatsEarnedNetA11y(String sum) {
    return 'Доход: $sum. Сумма, которая поступает вам после комиссии';
  }

  @override
  String sellerStatsDoneA11y(String count) {
    return 'Выполненные заказы: $count';
  }

  @override
  String sellerStatsResponseA11y(String time) {
    return 'Среднее время ответа: $time';
  }

  @override
  String get sellerStatsResponseNoneA11y =>
      'Среднее время ответа: пока нет данных';

  @override
  String get sellerStatsFactorWorkQuality => 'Качество работы';

  @override
  String get sellerStatsFactorDocuments => 'Документы';

  @override
  String get sellerStatsHintWorkQuality =>
      'Завершение заказов, соблюдение сроков и скорость';

  @override
  String get sellerStatsHintDocuments =>
      'Обязательные документы и заполненный профиль';

  @override
  String sellerStatsFactorScoreA11y(String label, String score) {
    return '$label: $score из 5';
  }

  @override
  String get sellerStatsInitialReviews =>
      'Оценок пока нет, поэтому взят начальный балл.';

  @override
  String get sellerStatsInitialHistory =>
      'Завершённых заказов пока нет, поэтому взят начальный балл.';

  @override
  String get sellerStatsSubInitial => 'начальный';

  @override
  String sellerStatsDocsComplete(String percent) {
    return 'Заполнено на $percent';
  }

  @override
  String get sellerStatsRulesRow => 'Как считается рейтинг';

  @override
  String sellerStatsCapTitle(String value) {
    return 'Рейтинг не поднимется выше $value';
  }

  @override
  String get sellerStatsCapText =>
      'Пока не загружены все обязательные документы, рейтинг остаётся на этом уровне. Загрузите документы ниже.';

  @override
  String get sellerStatsTipsTitle => 'Как повысить рейтинг';

  @override
  String get sellerStatsTipRequired => 'Обязательно';

  @override
  String get sellerStatsTipIdentity => 'Подтверждение личности';

  @override
  String get sellerStatsTipIdentityText => 'Подтвердите личность через MyID';

  @override
  String get sellerStatsTipLicense => 'Лицензия или удостоверение';

  @override
  String get sellerStatsTipLicenseText =>
      'Загрузите лицензию или удостоверение';

  @override
  String get sellerStatsTipQualification => 'Диплом и документы о квалификации';

  @override
  String get sellerStatsTipQualificationText =>
      'Загрузите диплом и сертификаты';

  @override
  String get sellerStatsTipExperience => 'Подтверждённый опыт работы';

  @override
  String get sellerStatsTipExperienceText =>
      'Добавьте опыт и отправьте его на проверку';

  @override
  String get sellerStatsTipProfile => 'Данные профиля';

  @override
  String get sellerStatsTipProfileText => 'Заполните профиль полностью';

  @override
  String get sellerStatsTipServices => 'Услуги с ценой';

  @override
  String get sellerStatsTipServicesText => 'Укажите цены на свои услуги';

  @override
  String get sellerTourTitle => 'Коротко покажу ваше рабочее место';

  @override
  String get sellerTourText =>
      'Покажу самые нужные места. Это займёт меньше минуты.';

  @override
  String get sellerTourTextLimited =>
      'Сначала пройдите проверку. Покажу, с чего начать.';

  @override
  String get sellerTourStart => 'Покажите';

  @override
  String get sellerTourNext => 'Далее';

  @override
  String get sellerTourDone => 'Понятно';

  @override
  String get sellerTourBalanceText =>
      'Это ваш общий баланс в Tezkor Himoya. Здесь видно, сколько вы заработали.';

  @override
  String get sellerTourAiText =>
      'Это TH AI, ваш помощник. Он ответит на любой ваш вопрос и ускорит вашу работу.';

  @override
  String get sellerTourSectionsText =>
      'Здесь ваши рабочие инструменты. Клиенты, задачи и файлы открываются одним нажатием.';

  @override
  String get sellerTourVerifyText =>
      'Сначала пройдите проверку. Заполните шаги и отправьте на проверку. После подтверждения клиенты смогут делать вам заказы.';

  @override
  String get sellerTourPrepText =>
      'Пока идёт проверка, заполните профиль. Клиенты увидят ваш график и опыт.';

  @override
  String get sellerTourOrdersTabText =>
      'Сюда приходят заказы клиентов. Откройте новый заказ, чтобы принять или отклонить его.';

  @override
  String get sellerTourServicesTabText =>
      'Здесь ваши услуги. Укажите, какую работу вы выполняете и по какой цене.';

  @override
  String get sellerV3KitTabServices => 'Мои услуги';

  @override
  String get sellerV3KitLockOrdersTitle => 'Заказы откроются после проверки';

  @override
  String get sellerV3KitLockOrdersText =>
      'Когда аккаунт пройдёт проверку, клиенты смогут оформлять у вас заказы. Завершите оставшиеся шаги.';

  @override
  String get sellerV3KitLockChatsTitle => 'Сообщения откроются после проверки';

  @override
  String get sellerV3KitLockChatsText =>
      'Когда аккаунт подтвердят, здесь будет переписка с клиентами.';

  @override
  String get sellerV3KitLockChatsClosedTitle => 'Сообщения пока закрыты';

  @override
  String get sellerV3KitLockChatsClosedText =>
      'Сообщения для вашего аккаунта временно закрыты. Если есть вопросы, напишите в поддержку.';

  @override
  String get sellerV3KitLockSupportAction => 'Написать в поддержку';

  @override
  String get sellerV3KitLockAiTitle => 'TH AI откроется после проверки';

  @override
  String get sellerV3KitLockAiText =>
      'Когда ваш аккаунт пройдёт проверку, TH AI поможет с вопросами по делам и законам. Завершите оставшиеся шаги.';

  @override
  String get sellerWorkTitle => 'Запросы';

  @override
  String get sellerWorkMyCases => 'Мои дела';

  @override
  String get sellerWorkNotAvailable => 'Этот раздел вам недоступен.';

  @override
  String get sellerWorkFileUnavailable =>
      'Этот файл нельзя открыть в приложении.';

  @override
  String get sellerWorkRemove => 'Убрать';

  @override
  String get sellerWorkAccept => 'Принять';

  @override
  String get sellerWorkDecline => 'Отклонить';

  @override
  String get sellerWorkAccepted => 'Принято';

  @override
  String get sellerWorkDeclined => 'Отклонено';

  @override
  String get sellerWorkOrderTaken => 'Этот заказ уже взял другой исполнитель';

  @override
  String get sellerWorkOrderExpired =>
      'Время на ответ истекло. Заказ передадут другому специалисту';

  @override
  String get sellerWorkOrderForbidden =>
      'У вас нет прав работать с этим заказом';

  @override
  String get sellerWorkRespondOver => 'Время ответа истекло';

  @override
  String get sellerWorkDeclineLead =>
      'Выберите причину. Клиент её не увидит, она нужна только для аналитики.';

  @override
  String get sellerWorkDeclineNote => 'Комментарий (необязательно)';

  @override
  String get sellerWorkDeclineNoteRequired => 'Комментарий (обязательно)';

  @override
  String get sellerWorkDeclineNotePh => 'Кратко поясните…';

  @override
  String get sellerWorkReasonCapacityOrConflict =>
      'Загруженность или конфликт интересов';

  @override
  String get sellerWorkReasonConflictOfInterest => 'Конфликт интересов';

  @override
  String get sellerWorkReasonNotMySpecialization => 'Не моя специализация';

  @override
  String get sellerWorkReasonBusy => 'Занят';

  @override
  String get sellerWorkReasonRegionFar => 'Регион далеко';

  @override
  String get sellerWorkReasonPriceMismatch => 'Цена не подходит';

  @override
  String get sellerWorkReasonDocumentsInsufficient => 'Недостаточно документов';

  @override
  String get sellerWorkReasonPriorDispute => 'Ранее был спор с этим клиентом';

  @override
  String get sellerWorkReasonSickOrVacation => 'Болезнь / отпуск';

  @override
  String get sellerWorkReasonOther => 'Другое';

  @override
  String get sellerWorkOfferTitle => 'Предложение заказа';

  @override
  String get sellerWorkOfferGone => 'Это предложение больше недоступно';

  @override
  String get sellerWorkOfferGoneText => 'Возможно, заказ уже взят или закрыт.';

  @override
  String get sellerWorkOpenOrder => 'Открыть заказ';

  @override
  String get sellerWorkFactService => 'Услуга';

  @override
  String get sellerWorkFactArea => 'Направление';

  @override
  String get sellerWorkFactRegion => 'Регион';

  @override
  String get sellerWorkFactCreated => 'Создано';

  @override
  String get sellerWorkFactDeadline => 'Срок ответа';

  @override
  String get sellerWorkStageNew => 'Новые';

  @override
  String get sellerWorkStageActive => 'Активные';

  @override
  String get sellerWorkStageCompleted => 'Завершённые';

  @override
  String get sellerWorkEmptyTab => 'В этом разделе ничего нет';

  @override
  String get sellerWorkOrderTitle => 'Заказ';

  @override
  String get sellerWorkOrderMissingTitle => 'Заказ не найден';

  @override
  String get sellerWorkOrderMissingText =>
      'Заказы без подтверждённой оплаты исполнителю не видны. После подтверждения оплаты заказ откроется здесь.';

  @override
  String get sellerWorkPhasePending => 'Ожидает оплаты';

  @override
  String get sellerWorkPhasePaid => 'Оплачен';

  @override
  String get sellerWorkPhaseInProgress => 'В работе';

  @override
  String get sellerWorkPhaseReview => 'Отмена на рассмотрении';

  @override
  String get sellerWorkPhaseCompleted => 'Завершён';

  @override
  String get sellerWorkPhaseRated => 'Оценён';

  @override
  String get sellerWorkPhaseCancelled => 'Отменён';

  @override
  String get sellerWorkPhaseAccepting => 'Ждём вашего ответа';

  @override
  String get sellerWorkResolutionNote =>
      'По заказу ожидается решение колл-центра.';

  @override
  String get sellerWorkNegTitle => 'Договорённость о цене';

  @override
  String get sellerWorkNegLeadSeller =>
      'Клиент предложил другую цену. Примите её, назовите свою или откажите.';

  @override
  String get sellerWorkNegLeadSellerDone =>
      'Ваш ответ отправлен клиенту. Результат появится здесь.';

  @override
  String get sellerWorkNegCurrentPrice => 'Текущая цена';

  @override
  String get sellerWorkNegClientOffer => 'Предложение клиента';

  @override
  String get sellerWorkNegCounterOffer => 'Предложение исполнителя';

  @override
  String get sellerWorkNegStateProposed => 'Ждём ответа';

  @override
  String get sellerWorkNegStateCountered => 'Исполнитель предложил свою цену';

  @override
  String get sellerWorkNegStateAccepted => 'Цена согласована';

  @override
  String get sellerWorkNegStateRejected => 'Отклонено';

  @override
  String get sellerWorkNegStateExpired => 'Срок истёк';

  @override
  String get sellerWorkNegAccept => 'Принять';

  @override
  String get sellerWorkNegCounter => 'Предложить свою цену';

  @override
  String get sellerWorkNegReject => 'Отклонить';

  @override
  String get sellerWorkNegCounterLabel => 'Ваша цена';

  @override
  String sellerWorkNegCounterHint(String max) {
    return 'Системная цена: $max. Выше неё указать нельзя.';
  }

  @override
  String get sellerWorkNegCounterHintNoMax =>
      'Напишите клиенту свою новую цену.';

  @override
  String sellerWorkNegCounterHintRange(String min, String max) {
    return 'Допустимая цена: от $min до $max.';
  }

  @override
  String get sellerWorkNegResponseNotePh =>
      'Например: объём большой, это окончательная цена';

  @override
  String get sellerWorkNegSendCounter => 'Отправить цену';

  @override
  String sellerWorkNegExpiresAt(String date) {
    return 'Ответить до: $date';
  }

  @override
  String get sellerWorkNegErrRequired => 'Введите цену.';

  @override
  String get sellerWorkNegErrPositive => 'Цена должна быть больше 0.';

  @override
  String sellerWorkNegErrAboveMax(String max) {
    return 'Цена не может быть выше системной ($max).';
  }

  @override
  String get sellerWorkNegErrAboveMaxNoValue =>
      'Цена не может быть выше системной.';

  @override
  String sellerWorkNegErrRange(String min, String max) {
    return 'Цена должна быть от $min до $max.';
  }

  @override
  String get sellerWorkNegErrRangeNoValue =>
      'Цена должна быть в допустимом диапазоне.';

  @override
  String sellerWorkNegErrBelowMin(String min) {
    return 'Цена должна быть не ниже $min.';
  }

  @override
  String get sellerWorkNegErrExpired => 'Срок предложения истёк.';

  @override
  String get sellerWorkNegErrNotAvailable =>
      'Для этой услуги договорённость о цене выключена.';

  @override
  String get sellerWorkNegErrAlreadyOpen =>
      'Уже есть предложение без ответа. Дождитесь ответа.';

  @override
  String get sellerWorkNegErrAlreadyResolved =>
      'На это предложение уже ответили. Данные обновлены.';

  @override
  String get sellerWorkNegErrRespond =>
      'Не удалось отправить ответ. Попробуйте ещё раз.';

  @override
  String get sellerWorkStartTitle => 'Начать работу';

  @override
  String get sellerWorkStartWhatTitle => 'Что произойдёт после старта';

  @override
  String get sellerWorkStartWhatChecklist => 'Чек-лист больше не меняется';

  @override
  String get sellerWorkStartWhatChat => 'Откроется чат услуги';

  @override
  String get sellerWorkStartWhatDeadline => 'Пойдёт срок выполнения';

  @override
  String get sellerWorkStartWhatNotify => 'Клиент получит уведомление';

  @override
  String sellerWorkStartDuration(String duration) {
    return 'Срок выполнения: $duration';
  }

  @override
  String get sellerWorkStartConfirmTitle => 'Начать работу сейчас?';

  @override
  String get sellerWorkStartConfirm => 'Да, начать';

  @override
  String get sellerWorkStartDoneTitle => 'Работа начата';

  @override
  String sellerWorkStartDoneDue(String date) {
    return 'Срок сдачи: $date.';
  }

  @override
  String get sellerWorkStartError =>
      'Не удалось начать работу. Попробуйте ещё раз.';

  @override
  String sellerWorkDurationMinute(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n минуты',
      many: '$n минут',
      few: '$n минуты',
      one: '$n минута',
    );
    return '$_temp0';
  }

  @override
  String sellerWorkDurationHour(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n часа',
      many: '$n часов',
      few: '$n часа',
      one: '$n час',
    );
    return '$_temp0';
  }

  @override
  String sellerWorkDurationDay(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n дня',
      many: '$n дней',
      few: '$n дня',
      one: '$n день',
    );
    return '$_temp0';
  }

  @override
  String sellerWorkDurationWeek(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n недели',
      many: '$n недель',
      few: '$n недели',
      one: '$n неделя',
    );
    return '$_temp0';
  }

  @override
  String sellerWorkDurationMonth(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n месяца',
      many: '$n месяцев',
      few: '$n месяца',
      one: '$n месяц',
    );
    return '$_temp0';
  }

  @override
  String get sellerWorkDurationBusiness => 'рабочие дни (пн–пт)';

  @override
  String get sellerWorkDurationCalendar => 'календарные дни';

  @override
  String get sellerWorkDurationStarts =>
      'Срок считается с момента, когда исполнитель начал работу.';

  @override
  String get sellerWorkChecklistTitle => 'Чек-лист';

  @override
  String get sellerWorkChecklistLead =>
      'Выполните каждый пункт или пропустите его с причиной. Клиент сразу видит изменения.';

  @override
  String sellerWorkChecklistProgress(int done, int total) {
    return 'Выполнено $done из $total';
  }

  @override
  String sellerWorkChecklistProgressRequired(int done, int total) {
    return 'Обязательные: $done из $total';
  }

  @override
  String get sellerWorkChecklistLocked =>
      'Заказ завершён. Чек-лист больше не меняется.';

  @override
  String get sellerWorkChecklistPaused =>
      'Пока запрос на отмену рассматривается, пункты менять нельзя.';

  @override
  String get sellerWorkChecklistStatusPending => 'Ожидает';

  @override
  String get sellerWorkChecklistStatusDone => 'Выполнено';

  @override
  String get sellerWorkChecklistStatusSkipped => 'Пропущено с причиной';

  @override
  String get sellerWorkChecklistMarkRequired => 'Обязательный';

  @override
  String get sellerWorkChecklistMarkComment => 'Нужен комментарий';

  @override
  String get sellerWorkChecklistMarkFile => 'Нужен файл';

  @override
  String get sellerWorkChecklistMarkImage => 'Нужно фото';

  @override
  String get sellerWorkChecklistStatusLabel => 'Статус';

  @override
  String get sellerWorkChecklistOptDone => 'Выполнено';

  @override
  String get sellerWorkChecklistOptSkip => 'Пропустить';

  @override
  String get sellerWorkChecklistOptPending => 'Ещё не выполнено';

  @override
  String get sellerWorkChecklistComment => 'Комментарий';

  @override
  String get sellerWorkChecklistCommentRequired => 'Комментарий (обязательно)';

  @override
  String get sellerWorkChecklistReason => 'Причина пропуска (обязательно)';

  @override
  String get sellerWorkChecklistCommentPh =>
      'Например: договор проверен, найдено 3 риска';

  @override
  String get sellerWorkChecklistReasonPh =>
      'Например: клиент не предоставил этот документ';

  @override
  String get sellerWorkChecklistFiles => 'Файлы';

  @override
  String get sellerWorkChecklistImages => 'Фото';

  @override
  String get sellerWorkChecklistAttach => 'Прикрепить файл';

  @override
  String get sellerWorkChecklistAttachImage => 'Добавить фото';

  @override
  String sellerWorkChecklistFilesHint(int mb) {
    return 'Файлы также попадут в чат заказа. Каждый до $mb МБ.';
  }

  @override
  String sellerWorkChecklistUploadHint(int mb) {
    return 'Каждый файл до $mb МБ.';
  }

  @override
  String get sellerWorkChecklistNoRoom =>
      'Чтобы прикрепить файл, нужен чат заказа.';

  @override
  String get sellerWorkChecklistNeedReason =>
      'Чтобы пропустить пункт, напишите причину.';

  @override
  String get sellerWorkChecklistNeedComment =>
      'Для этого пункта нужен комментарий.';

  @override
  String get sellerWorkChecklistNeedFile =>
      'Прикрепите к этому пункту хотя бы один файл.';

  @override
  String get sellerWorkChecklistNeedImage =>
      'Для этого пункта добавьте хотя бы одно фото.';

  @override
  String get sellerWorkChecklistNoSkipRequired =>
      'Обязательный пункт нельзя пропустить. Выполните его.';

  @override
  String sellerWorkChecklistSaved(String title) {
    return 'Пункт «$title» сохранён';
  }

  @override
  String get sellerWorkChecklistSaveError =>
      'Не удалось сохранить пункт. Попробуйте ещё раз.';

  @override
  String sellerWorkTooBig(int mb) {
    return 'Файлы больше $mb МБ не добавлены.';
  }

  @override
  String get sellerWorkSupTitle => 'Запросить доплату';

  @override
  String get sellerWorkSupRule24h =>
      'Запрос действует 24 часа. Клиент оплачивает его через Click или ATMOS.';

  @override
  String get sellerWorkSupRulePause =>
      'До подтверждения работа приостанавливается.';

  @override
  String get sellerWorkSupRuleIncrease =>
      'Только дополнения, заданные Tezkor Himoya; новая сумма должна быть больше оплаченной.';

  @override
  String get sellerWorkSupAlreadyPaid => 'Опции, которые клиент уже оплатил';

  @override
  String get sellerWorkSupNoOptions =>
      'Для этой услуги не осталось дополнительных опций.';

  @override
  String get sellerWorkSupPickTitle => 'Выберите дополнительные опции';

  @override
  String get sellerWorkSupPaidTotal => 'Уже оплачено';

  @override
  String get sellerWorkSupNewTotal => 'Новая итоговая цена';

  @override
  String get sellerWorkSupNoteLabel => 'Комментарий клиенту';

  @override
  String get sellerWorkSupNotePh => 'Коротко объясните, зачем нужна опция';

  @override
  String get sellerWorkSupSubmit => 'Отправить запрос';

  @override
  String get sellerWorkSupSent =>
      'Запрос на доплату отправлен. Клиент оплатит его через Click или ATMOS.';

  @override
  String get sellerWorkSupError =>
      'Не удалось отправить запрос. Попробуйте ещё раз.';

  @override
  String get sellerWorkSupOptionsFailed => 'Не удалось загрузить опции.';

  @override
  String get sellerWorkSupQuoteFailed => 'Не удалось рассчитать цену.';

  @override
  String get sellerWorkSupPending => 'Ожидается доплата';

  @override
  String get sellerWorkSupPendingSeller =>
      'Клиент оплачивает через Click или ATMOS. До оплаты работа приостановлена. Запрос действует 24 часа.';

  @override
  String get sellerWorkSupApproved => 'Доплата подтверждена';

  @override
  String get sellerWorkSupApprovedText =>
      'Новая итоговая цена вступила в силу, работа продолжается.';

  @override
  String get sellerWorkSupRejected => 'Доплата отклонена';

  @override
  String get sellerWorkSupRejectedText =>
      'Работа продолжается на прежних условиях.';

  @override
  String get sellerWorkSupEscalated => 'Доплата передана оператору';

  @override
  String get sellerWorkSupEscalatedText =>
      'Не подтверждено за 24 часа. Теперь вопрос решит оператор.';

  @override
  String get sellerWorkSupExpired => 'Срок доплаты истёк';

  @override
  String get sellerWorkSupExpiredText => 'Запрос не подтвердили за 24 часа.';

  @override
  String get sellerWorkSupCancelled => 'Доплата отменена';

  @override
  String get sellerWorkSupCancelledText =>
      'Оператор заменил или отменил запрос.';

  @override
  String get sellerWorkSupOptions => 'Дополнительные опции';

  @override
  String get sellerWorkSupAmount => 'Сумма доплаты';

  @override
  String sellerWorkSupExpiresAt(String date) {
    return 'Срок: $date';
  }

  @override
  String get sellerWorkPausedHint =>
      'Работа приостановлена до подтверждения доплаты';

  @override
  String get sellerWorkCompleteTitle => 'Завершить работу с результатом';

  @override
  String get sellerWorkCompleteLead =>
      'Напишите клиенту результат или прикрепите файл. После завершения у клиента откроется 15-минутное окно оценки.';

  @override
  String get sellerWorkCompleteTextLabel => 'Текст результата';

  @override
  String get sellerWorkCompleteTextPh =>
      'Например: консультация проведена, письменное заключение подготовлено и приложено';

  @override
  String get sellerWorkCompleteFilesLabel => 'Файлы результата';

  @override
  String get sellerWorkCompleteNoRoom =>
      'Чтобы прикрепить файл, чат заказа должен быть открыт. Опишите результат текстом.';

  @override
  String sellerWorkCompleteFilesHint(int n, int mb) {
    return 'До $n файлов, каждый до $mb МБ. Файлы также появятся в чате заказа.';
  }

  @override
  String get sellerWorkCompleteRequired =>
      'Чтобы завершить, напишите результат или прикрепите файл.';

  @override
  String get sellerWorkCompleteCaption => 'Результат работы';

  @override
  String get sellerWorkCompleteConfirm => 'Завершить с результатом';

  @override
  String get sellerWorkCompleteError =>
      'Не удалось завершить. Попробуйте ещё раз.';

  @override
  String get sellerWorkCompletePendingTitle =>
      'Перед завершением выполните обязательные пункты';

  @override
  String sellerWorkCompletePendingCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other:
          '$n обязательного пункта ещё не выполнены и не пропущены с причиной.',
      many:
          '$n обязательных пунктов ещё не выполнены и не пропущены с причиной.',
      few: '$n обязательных пункта ещё не выполнены и не пропущены с причиной.',
      one: '$n обязательный пункт ещё не выполнен и не пропущен с причиной.',
    );
    return '$_temp0';
  }

  @override
  String sellerWorkCompleteBlockedItem(int n) {
    return 'Пункт $n';
  }

  @override
  String get sellerWorkCompleteDone => 'Заказ завершён';

  @override
  String get sellerWorkCompleteDoneTitle => 'Результат передан';

  @override
  String get sellerWorkCompleteDoneText =>
      'Клиент посмотрит результат и оценит работу.';

  @override
  String get sellerWorkCancelProblemTitle => 'Возникла проблема?';

  @override
  String get sellerWorkCancelProblemLead =>
      'Если работу нельзя продолжить, запросите отмену. Оператор рассмотрит запрос.';

  @override
  String get sellerWorkCancelRequest => 'Запросить отмену';

  @override
  String get sellerWorkCancelDialogTitle => 'Запрос на отмену заказа';

  @override
  String get sellerWorkCancelDialogLead =>
      'Оплаченную работу нельзя отменить самостоятельно. Подробно опишите причину. Оператор рассмотрит её, а до решения срок приостанавливается.';

  @override
  String get sellerWorkCancelReasonPh =>
      'Например: клиент не даёт нужные документы, я просил трижды';

  @override
  String sellerWorkCancelReasonShort(int n) {
    return 'Опишите причину подробнее: не меньше $n символов.';
  }

  @override
  String get sellerWorkCancelSubmit => 'Отправить запрос';

  @override
  String get sellerWorkCancelReviewTitle => 'Запрос на отмену рассматривается';

  @override
  String get sellerWorkCancelReviewSeller =>
      'Ваш запрос отправлен оператору. До решения срок приостановлен.';

  @override
  String get sellerWorkCancelReviewReason => 'Причина';

  @override
  String sellerWorkCancelReviewSent(String date) {
    return 'Отправлено: $date';
  }

  @override
  String get sellerWorkCancelResolvedNote => 'Комментарий оператора';

  @override
  String sellerWorkCancelNewPrice(String price) {
    return 'Новая цена: $price';
  }

  @override
  String get sellerWorkOutcomeContinue => 'Работа продолжается.';

  @override
  String get sellerWorkOutcomeNewPrice => 'Для заказа установлена новая цена.';

  @override
  String get sellerWorkOutcomeCancel => 'Заказ отменён.';

  @override
  String get sellerWorkOutcomeReassign => 'Заказ передан другому исполнителю.';

  @override
  String get sellerWorkOutcomeRefund => 'Начат возврат денег.';

  @override
  String get sellerWorkOutcomeOther => 'Подробности решения смотрите в заказе.';

  @override
  String get sellerWorkCancelGroupChatText =>
      'Решение обсуждается в отдельном чате. Основной чат не меняется.';

  @override
  String get sellerWorkCancelOpenGroupChat => 'Открыть чат с оператором';

  @override
  String get sellerWorkCancelDiscussionClosed =>
      'Колл-центр закрыл обсуждение. Историю можно читать, новые сообщения отправить нельзя.';

  @override
  String get sellerWorkCancelDiscussionHistory => 'История обсуждения';

  @override
  String get sellerWorkCancelOrderTitle => 'Отмена заказа';

  @override
  String get sellerWorkCancelOrderLead =>
      'Заказ будет отменён. О дальнейших шагах по оплате сообщим отдельно.';

  @override
  String get sellerWorkCancelOrderConfirm => 'Да, отменить';

  @override
  String get sellerWorkResultTitle => 'Результат работы';

  @override
  String get sellerWorkFactClient => 'Клиент';

  @override
  String get sellerWorkFactPhone => 'Телефон';

  @override
  String get sellerWorkPhoneHidden => 'Скрыт';

  @override
  String get sellerWorkPhoneAfterPayment => 'Откроется после оплаты';

  @override
  String get sellerWorkPhoneServiceClosed => 'Скрыт после завершения услуги';

  @override
  String get sellerWorkFactPackage => 'Пакет';

  @override
  String get sellerWorkFactChannel => 'Связь';

  @override
  String get sellerWorkFactContactSpeed => 'Скорость связи';

  @override
  String get sellerWorkFactTime => 'Удобное время';

  @override
  String get sellerWorkFactOrdered => 'Создан';

  @override
  String get sellerWorkFactStarted => 'Работа начата';

  @override
  String get sellerWorkFactDue => 'Срок сдачи';

  @override
  String get sellerWorkFactCompleted => 'Завершён';

  @override
  String get sellerWorkFactDuration => 'Срок выполнения';

  @override
  String get sellerWorkFactOptions => 'Выбранные опции';

  @override
  String get sellerWorkChannelChat => 'Чат';

  @override
  String get sellerWorkChannelAudio => 'Аудиозвонок';

  @override
  String get sellerWorkChannelVideo => 'Видеозвонок';

  @override
  String get sellerWorkChannelMeeting => 'Встреча';

  @override
  String get sellerWorkOpenChat => 'Открыть чат';

  @override
  String get sellerWorkViewChat => 'Посмотреть чат';

  @override
  String get sellerWorkUrgentEmptyTitle => 'Пока нет дел';

  @override
  String get sellerWorkUrgentEmptyText =>
      'Как только вас назначат на запрос Tezkor Advokat, он появится здесь.';

  @override
  String get sellerWorkUrgentUnavailable => 'Срочные дела вам недоступны.';

  @override
  String get sellerWorkKindVideoConsultation => 'Видеоконсультация с адвокатом';

  @override
  String get sellerWorkKindExpressVideoConsultation =>
      'Срочная юридическая консультация по видеосвязи';

  @override
  String get sellerWorkKindTrafficAccidentConsultation => 'Консультация по ДТП';

  @override
  String get sellerWorkKindChatConsultation => 'Консультация в чате';

  @override
  String get sellerWorkKindSecondOpinionSingle =>
      'Второе мнение — один адвокат';

  @override
  String get sellerWorkKindSecondOpinionGroup =>
      'Второе мнение — группа адвокатов';

  @override
  String get sellerWorkKindUrgentConsultation => 'Срочная консультация';

  @override
  String get sellerWorkUrgentReadOnly => 'Только просмотр';

  @override
  String get sellerWorkUrgentJoinMeeting => 'Войти во встречу';

  @override
  String get sellerWorkUrgentJoinPending =>
      'Встреча откроется здесь, как только её запустит оператор.';

  @override
  String sellerWorkUrgentScheduledFor(String when) {
    return 'Назначено: $when';
  }

  @override
  String get sellerWorkUrgentScheduledLabel => 'Назначено';

  @override
  String get sellerWorkUrgentClientHidden => 'Имя клиента не передано';

  @override
  String get sellerWorkUrgentNoNeed => 'Клиент не оставил описания';

  @override
  String get sellerWorkUrgentDirections => 'Направления';

  @override
  String get sellerWorkUrgentAttachments => 'Вложения';

  @override
  String get sellerWorkUrgentVoice => 'Голосовое сообщение';

  @override
  String sellerWorkUrgentSeconds(int n) {
    return '$n сек';
  }

  @override
  String get sellerWorkUrgentPanel => 'Группа адвокатов';

  @override
  String sellerWorkUrgentLawyerCount(int n) {
    return '$n адвокатов';
  }

  @override
  String get sellerWorkUrgentOperator => 'Дежурный адвокат';

  @override
  String get sellerWorkUrgentAssigned => 'Назначенный адвокат';

  @override
  String sellerWorkUrgentMinutes(int n) {
    return '$n минут';
  }

  @override
  String get sellerWorkUrgentResult => 'Результат';

  @override
  String get sellerWorkUrgentNextAction => 'Следующий шаг';

  @override
  String get sellerWorkUrgentSla => 'Срок ответа';

  @override
  String get sellerWorkUrgentSlaOver => 'Срок истёк';

  @override
  String get sellerWorkUrgentCompleteChat => 'Завершить чат';

  @override
  String get sellerWorkUrgentCompleteConfirm =>
      'Завершить чат? После завершения отправка новых сообщений будет недоступна.';

  @override
  String get sellerWorkUrgentCompleteSummary => 'Итог';

  @override
  String get sellerWorkUrgentCompleteSummaryPh =>
      'Групповая чат-консультация завершена.';

  @override
  String get sellerWorkUrgentCompleted => 'Чат завершён';

  @override
  String get sellerWorkUrgentJoinFailed => 'Не удалось подключиться к встрече.';

  @override
  String get sellerWorkStatusOpenPool => 'В очереди';

  @override
  String get sellerWorkStatusClaimed => 'Взято в работу';

  @override
  String get sellerWorkStatusScheduled => 'Запланировано';

  @override
  String get sellerWorkStatusInProgress => 'В работе';

  @override
  String get sellerWorkStatusMeetingActive => 'Идёт встреча';

  @override
  String get sellerWorkStatusCompleted => 'Завершено';

  @override
  String get sellerWorkStatusCancelled => 'Отменено';

  @override
  String get sellerWorkStatusExpired => 'Истекло';

  @override
  String get sellerWorkStatusNew => 'Новое';

  @override
  String get sellerWorkStatusActive => 'Активно';

  @override
  String get sellerWorkStatusInvestigation => 'Следствие';

  @override
  String get sellerWorkStatusCourt => 'Суд';

  @override
  String get sellerWorkStatusAppeal => 'Апелляция';

  @override
  String get sellerWorkStatusArchived => 'В архиве';

  @override
  String get sellerWorkOrderNew => 'Новый';

  @override
  String get sellerWorkOrderWaitingInfo => 'Ожидаются сведения';

  @override
  String get sellerWorkOrderWaitingDocs => 'Ожидаются документы';

  @override
  String get sellerWorkOrderWaitingPayment => 'Ожидает оплаты';

  @override
  String get sellerWorkOrderFullPaymentRequired => 'Ожидает полной оплаты';

  @override
  String get sellerWorkOrderPending => 'Ждём ответа исполнителя';

  @override
  String get sellerWorkOrderCancellationReview => 'Отмена на рассмотрении';

  @override
  String get sellerWorkOrderSellerSelection => 'Подбор исполнителя';

  @override
  String get sellerWorkOrderSentToSeller => 'Отправлен исполнителю';

  @override
  String get sellerWorkOrderPaid => 'Оплачен';

  @override
  String get sellerWorkOrderAccepted => 'Принят';

  @override
  String get sellerWorkOrderStarted => 'Работа начата';

  @override
  String get sellerWorkOrderInProgress => 'В работе';

  @override
  String get sellerWorkOrderResultReady => 'Результат готов';

  @override
  String get sellerWorkOrderQualityCheck => 'На проверке качества';

  @override
  String get sellerWorkOrderDelivered => 'Передан';

  @override
  String get sellerWorkOrderClientConfirmation => 'Ждёт подтверждения клиента';

  @override
  String get sellerWorkOrderCompleted => 'Завершён';

  @override
  String get sellerWorkOrderRated => 'Оценён';

  @override
  String get sellerWorkOrderLost => 'Не состоялся';

  @override
  String get sellerWorkOrderCancelled => 'Отменён';

  @override
  String get sellerWorkOrderDeclined => 'Отклонён';

  @override
  String get sellerWorkOrderResolutionRequired => 'Ожидает решения';

  @override
  String get sellerWorkOrderRefundPending => 'Идёт возврат';

  @override
  String get sellerWorkOrderRefunded => 'Возвращён';

  @override
  String get sellerWorkOrderPartlyRefunded => 'Частично возвращён';

  @override
  String get sellerWorkOrderReassigned => 'Передан другому специалисту';

  @override
  String get sellerWorkDocTitle => 'Запрос на документ';

  @override
  String get sellerWorkDocEmpty => 'Пока нет запросов';

  @override
  String get sellerWorkDocEmptyText =>
      'Когда клиент выберет «Подготовить с адвокатом», запросы появятся здесь.';

  @override
  String get sellerWorkDocPoolEmpty => 'Пока нет открытых запросов.';

  @override
  String get sellerWorkDocBadgeSent => 'Отправлен';

  @override
  String get sellerWorkDocStatusFileReady => 'Документ готов';

  @override
  String get sellerWorkFlowTemplate => 'По шаблону';

  @override
  String get sellerWorkFlowScratch => 'С нуля';

  @override
  String get sellerWorkFlowReview => 'Проверка документа';

  @override
  String get sellerWorkDocService => 'Услуга';

  @override
  String get sellerWorkDocDocument => 'Документ';

  @override
  String get sellerWorkDocCreated => 'Создано';

  @override
  String get sellerWorkDocNeed => 'Потребность клиента';

  @override
  String get sellerWorkDocAnswers => 'Данные, заполненные клиентом';

  @override
  String get sellerWorkDocTemplate => 'Оригинальный шаблон';

  @override
  String get sellerWorkDocNoTemplate => 'Файл шаблона не найден';

  @override
  String get sellerWorkDocClaim => 'Взять в работу';

  @override
  String get sellerWorkDocClaimedOk => 'Вы взяли в работу';

  @override
  String get sellerWorkDocClaimedByOther =>
      'Этот запрос уже взял другой адвокат.';

  @override
  String get sellerWorkDocClaimError =>
      'Не удалось взять запрос. Попробуйте снова.';

  @override
  String get sellerWorkDocLocked => 'Редактор закрыт';

  @override
  String get sellerWorkDocChooseFile => 'Выбрать файл';

  @override
  String get sellerWorkDocFilePlaceholder => 'Файл не выбран';

  @override
  String get sellerWorkDocInvalidFileType => 'Загружайте только DOCX-файл';

  @override
  String get sellerWorkDocFulfillSubmit => 'Отправить клиенту';

  @override
  String get sellerWorkDocFulfilled => 'Документ отправлен клиенту';

  @override
  String get sellerWorkDocFulfillError =>
      'Не удалось отправить. Попробуйте ещё раз.';

  @override
  String get sellerWorkDocEditorFile => 'Черновик';

  @override
  String get sellerWorkDocSaveDraft => 'Сохранить черновик';

  @override
  String sellerWorkDocDraftSavedAt(String time) {
    return 'Сохранено: $time';
  }

  @override
  String get sellerWorkDocDraftError =>
      'Не удалось сохранить. Попробуйте снова.';

  @override
  String get sellerWorkDocFinalize => 'Отправить клиенту';

  @override
  String get sellerWorkDocFinalizeConfirmText =>
      'Документ будет отправлен клиенту. Продолжить?';

  @override
  String get sellerWorkDocFinalizeConfirmYes => 'Да, отправить';

  @override
  String get sellerWorkDocFinalizeSent => 'Отправлено клиенту';

  @override
  String get sellerWorkDocFinalizeError =>
      'Не удалось завершить. Попробуйте снова.';

  @override
  String get sellerWorkDocFinalizeNotesDefault => 'Документ подготовлен';

  @override
  String get sellerWorkDocFinalFile => 'Готовый документ';

  @override
  String get sellerWorkDocNoFinalYet => 'Готового файла пока нет.';

  @override
  String get sellerWorkDocNeedClaimTitle => 'Это дело ещё не взято';

  @override
  String get sellerWorkDocNeedClaimLead =>
      'Чтобы открыть редактор, сначала возьмите дело в работу.';

  @override
  String get sellerWorkDocBlockedTitle => 'Редактор не открылся';

  @override
  String get sellerWorkDocBlockedFallback =>
      'Редактор по этому запросу закрыт. Причина не указана. Повторите попытку или напишите в поддержку.';

  @override
  String get sellerWorkDocBlockedNoSystem =>
      'Для этого документа встроенный редактор не поддерживается. Скачайте файл, отредактируйте его и загрузите готовый вариант.';

  @override
  String get sellerWorkDocStartMeeting => 'Начать встречу';

  @override
  String get sellerWorkDocMeetingHint =>
      'Встреча на 15 минут, при необходимости продлевается';

  @override
  String get sellerWorkDocMeetingTitle => 'Встреча по документу';

  @override
  String get sellerWorkDocMeetingError => 'Не удалось начать встречу.';

  @override
  String get sellerWorkCasesEmptyTitle => 'Пока нет дел';

  @override
  String get sellerWorkCasesEmptyText => 'Ваши дела появятся здесь.';

  @override
  String get sellerWorkCaseNotFound => 'Дело не найдено';

  @override
  String get sellerWorkCaseStatus => 'Статус';

  @override
  String get sellerWorkCaseStage => 'Этап';

  @override
  String get sellerWorkCaseStagePh => 'напр. Следствие';

  @override
  String get sellerWorkCaseNextAction => 'Следующее действие';

  @override
  String get sellerWorkCaseNextActionPh => 'Что дальше';

  @override
  String get sellerWorkCaseSaved => 'Дело обновлено';

  @override
  String get sellerWorkCaseSaveFailed => 'Дело не сохранено';

  @override
  String get sellerWorkCaseReadOnly => 'У вас нет прав изменять это дело.';

  @override
  String get sellerWorkFlowEmpty => 'Изменений статуса пока нет.';

  @override
  String get sellerWorkFlowNextStep => 'Следующий шаг';

  @override
  String sellerWorkFlowMoved(String status) {
    return 'Статус обновлён: $status';
  }

  @override
  String get sellerWorkFlowConflict =>
      'Это действие сейчас недоступно. Статус уже изменился.';

  @override
  String get sellerWorkFlowForbidden =>
      'У вас нет права менять статус этого заказа.';

  @override
  String get sellerWorkFlowActionStarted => 'Начать работу';

  @override
  String get sellerWorkFlowActionInProgress => 'В работе';

  @override
  String get sellerWorkFlowActionResultReady => 'Результат готов';

  @override
  String get sellerWorkFlowActionDelivered => 'Передать клиенту';

  @override
  String get sellerWorkFlowActionWaitingInfo => 'Запросить информацию';

  @override
  String get sellerWorkFlowActionWaitingDocs => 'Запросить документы';

  @override
  String get sellerWorkErrAssignmentNotAccepting =>
      'Этот заказ сейчас нельзя принять.';

  @override
  String get sellerWorkErrAssignmentNotDeclinable =>
      'От этого заказа уже нельзя отказаться.';

  @override
  String get sellerWorkErrDeclineReasonRequired => 'Выберите причину отказа.';

  @override
  String get sellerWorkErrDeadlineExpired => 'Время на ответ истекло.';

  @override
  String get sellerWorkErrResultRequired =>
      'Чтобы завершить, напишите результат или прикрепите файл.';

  @override
  String get sellerWorkErrChecklistIncomplete =>
      'Обязательные пункты ещё не выполнены. Выполните их или пропустите с указанием причины, затем завершите заказ снова.';

  @override
  String get sellerWorkErrUnknownPriceOptions =>
      'Одна из выбранных опций больше недоступна. Список опций обновлён.';

  @override
  String get sellerWorkErrDuplicatePriceOption =>
      'Одна опция выбрана дважды. Проверьте выбор.';

  @override
  String get sellerWorkErrNegativePriceAdjustment =>
      'Опция не может уменьшать цену. Список опций обновлён.';

  @override
  String get sellerWorkErrAdditionalMustIncrease =>
      'Доплата должна увеличивать итоговую цену. Выберите другую опцию.';

  @override
  String get sellerWorkErrAdditionalNotAllowed =>
      'Для этого заказа нельзя запросить доплату.';

  @override
  String get sellerWorkErrActiveOrderNotFound =>
      'Этот заказ сейчас не активен, поэтому запросить отмену нельзя. Обновите страницу.';

  @override
  String get sellerWorkErrReviewAlreadyOpen =>
      'По этому заказу запрос на отмену уже открыт.';

  @override
  String get sellerWorkErrCallcenterRoleRequired =>
      'Эта очередь доступна только операторам колл-центра. Если нужен доступ, обратитесь к администратору.';

  @override
  String get sellerWorkAreaCriminal => 'Уголовные дела';

  @override
  String get sellerWorkAreaEconomic => 'Экономические дела';

  @override
  String get sellerWorkAreaCivil => 'Гражданские дела';

  @override
  String get sellerWorkAreaFamily => 'Семейные дела';

  @override
  String get sellerWorkAreaLabor => 'Трудовые споры';

  @override
  String get sellerWorkAreaAdministrative => 'Административные дела';

  @override
  String get sellerWorkAreaTax => 'Налоговые споры';

  @override
  String get sellerWorkKindUrgent => 'Срочные';

  @override
  String get sellerWorkKindDocuments => 'Документы';

  @override
  String sellerWorkDueOn(String date) {
    return 'Сдать до $date';
  }

  @override
  String get sellerWorkOverdue => 'Срок истёк';

  @override
  String sellerWorkOverdueSince(String date) {
    return 'Срок истёк: $date';
  }

  @override
  String get sellerWorkDeadlinePaused => 'Срок приостановлен';

  @override
  String get sellerWorkPaidSafe => 'Оплачено, под защитой Tezkor Himoya';

  @override
  String get sellerWorkLeadInProgress =>
      'Заполните чек-лист и передайте клиенту готовый результат.';

  @override
  String get sellerWorkClientRating => 'Оценка клиента';

  @override
  String sellerWorkDeliverLeft(int n) {
    return 'До завершения осталось обязательных пунктов: $n';
  }

  @override
  String get sellerWorkAcceptConfirmTitle => 'Принять заказ?';

  @override
  String get sellerWorkAcceptConfirmText =>
      'Заказ будет закреплён за вами, и откроется защищённый чат с клиентом.';

  @override
  String get sellerWorkAcceptConfirmYes => 'Да, принять';

  @override
  String get sellerWorkDetailsTitle => 'Подробности';

  @override
  String get sellerWorkAcceptedText =>
      'Заказ закреплён за вами. Можно приступать к работе.';

  @override
  String get sellerWorkDeclinedText =>
      'Предложение будет передано другим специалистам.';

  @override
  String get sellerWorkOpenRequest => 'Ответить';

  @override
  String get sellerWorkUrgentStepDone => 'Завершено';

  @override
  String get sellerWorkDocDeliveredText =>
      'Документ отправлен клиенту. Он может скачать его в приложении.';

  @override
  String get sellerWorkShowLess => 'Свернуть';

  @override
  String sellerWorkCaseDue(String date) {
    return 'Срок: $date';
  }

  @override
  String get sellerWorkLiveHeadline => 'Срок ответа';

  @override
  String get sellerWorkLiveTitle => 'Ответьте на заказ';

  @override
  String get sellerWorkLiveLeft => 'осталось';

  @override
  String get sellerWorkLiveAnswered => 'Ответ отправлен';

  @override
  String get sellerWorkLiveExpired => 'Время ответа истекло';

  @override
  String get sellerWorkOrdersEmptyTitle => 'Заказов пока нет';

  @override
  String get sellerWorkAiQuestionsTitle => 'Вопросы клиенту · TH AI';

  @override
  String get sellerWorkAiQuestionsSummary =>
      'Подскажет, какие сведения нужны для работы';

  @override
  String get sellerWorkAiQuestionsLead =>
      'TH AI подготовит уточняющие вопросы клиенту по заказу.';

  @override
  String get sellerWorkAiQuestionsMake => 'Подготовить вопросы';

  @override
  String get sellerWorkAiQuestionsLoading =>
      'TH AI готовит вопросы. Это может занять до 20 секунд.';

  @override
  String get sellerWorkAiQuestionsHint =>
      'Отметьте нужные. Они появятся в поле ввода чата, отредактируйте и отправьте сами.';

  @override
  String sellerWorkAiQuestionsToChat(int n) {
    return 'В чат · $n';
  }

  @override
  String sellerWorkUrgentPanelOthers(String names) {
    return 'Другие адвокаты группы: $names';
  }

  @override
  String sellerWorkUrgentPanelYou(String name) {
    return '$name (вы)';
  }

  @override
  String get sellerWorkPillPriceTurn => 'Ответьте по цене';

  @override
  String get sellerWorkPillTaken => 'Взял другой исполнитель';

  @override
  String get sellerWorkPillForbidden => 'Нет доступа';

  @override
  String get sellerWorkPillRework => 'Доработка';

  @override
  String get sellerWorkPillCancelReview => 'Запрос на отмену';

  @override
  String get sellerWorkPillDocument => 'Запрос документа';

  @override
  String get sellerWorkCompleteNoticeTitle => 'Завершить услугу?';

  @override
  String get sellerWorkCompleteNoticeText =>
      'Оставшаяся сумма будет переведена после 15-минутной проверки. Если за это время клиент подаст жалобу, выплата будет приостановлена до решения вопроса.';

  @override
  String get sellerWorkCompleteAmtReleased => 'Уже отправлено на выплату';

  @override
  String get sellerWorkCompleteAmtOnCompletion => 'При завершении';

  @override
  String get sellerWorkCompleteAmtAfterWindow => 'Через 15 минут';

  @override
  String get sellerWorkCompleteAmtHeld => 'Удержано';

  @override
  String get sellerWorkCompleteNoticeConfirm => 'Да, завершить';

  @override
  String get sellerWorkCompleteNoticeKeep => 'Не сейчас';

  @override
  String get sellerWorkV3UrgentPageTitle => 'Срочный запрос';

  @override
  String get sellerWorkV3CaseTitle => 'Дело';

  @override
  String sellerWorkV3CreatedAt(String date) {
    return 'Создан: $date';
  }

  @override
  String sellerWorkV3RequestedAt(String date) {
    return 'Запрос: $date';
  }

  @override
  String get sellerWorkV3ClientNeed => 'Запрос клиента';

  @override
  String get sellerWorkV3UrgentAssigned => 'Назначено вам';

  @override
  String get sellerWorkV3UrgentChatText => 'Клиент ждёт вашего ответа в чате';

  @override
  String get sellerWorkV3UrgentScheduled => 'Встреча назначена';

  @override
  String get sellerWorkV3UrgentActive => 'Консультация идёт';

  @override
  String get sellerWorkV3UrgentDone => 'Консультация завершена';

  @override
  String get sellerWorkV3UrgentDetails => 'Детали запроса';

  @override
  String get sellerWorkV3Channel => 'Способ связи';

  @override
  String get sellerWorkV3MeetingLength => 'Длительность встречи';

  @override
  String get sellerWorkV3MeetingNote => 'Комментарий к встрече';

  @override
  String get sellerWorkV3ClientPhone => 'Телефон клиента';

  @override
  String get sellerWorkV3History => 'История';

  @override
  String get sellerWorkV3Optional => 'Необязательно';

  @override
  String get sellerWorkV3Note => 'Заметка';

  @override
  String get sellerWorkV3Completing => 'Завершаем…';

  @override
  String get sellerWorkV3Saving => 'Сохраняем…';

  @override
  String get sellerWorkV3Sending => 'Отправляем…';

  @override
  String get sellerWorkV3DocNew => 'Новый запрос';

  @override
  String get sellerWorkV3DocPrepare => 'Подготовьте документ';

  @override
  String get sellerWorkV3DocPrepareText =>
      'Скачайте шаблон, подготовьте документ в Word и отправьте клиенту';

  @override
  String get sellerWorkV3DocLegacyText =>
      'Загрузите готовый DOCX и отправьте клиенту';

  @override
  String get sellerWorkV3DocSteps => 'Сдача документа';

  @override
  String get sellerWorkV3DocStep1 => 'Скачайте шаблон';

  @override
  String get sellerWorkV3DocStep1Text =>
      'Откройте в Word и заполните данными клиента';

  @override
  String get sellerWorkV3DocStep2 => 'Выберите готовый DOCX';

  @override
  String get sellerWorkV3DocStep2Text => 'Принимается только файл .docx';

  @override
  String get sellerWorkV3DocStep3 => 'Отправьте клиенту';

  @override
  String get sellerWorkV3DocStep3Text =>
      'Документ сразу появится в приложении клиента';

  @override
  String get sellerWorkV3DocChangeFile => 'Выбрать другой файл';

  @override
  String get sellerWorkV3DocClientData => 'Данные клиента';

  @override
  String get sellerWorkV3DocMeeting => 'Встреча с клиентом';

  @override
  String get sellerWorkV3DocEditor => 'Документ в редакторе';

  @override
  String get sellerWorkV3DocEditorWeb => 'Редактор на сайте';

  @override
  String get sellerWorkV3DocEditorDraft => 'Текстовый черновик';

  @override
  String get sellerWorkV3DocEditorWebText =>
      'Если вы правили документ в редакторе на сайте, отправьте его клиенту отсюда.';

  @override
  String get sellerWorkV3DocEditorDraftText =>
      'Можно написать текст здесь и отправить его клиенту.';

  @override
  String get sellerWorkV3Draft => 'Черновик';

  @override
  String get sellerWorkV3CaseUpdate => 'Обновить статус и этап';

  @override
  String get sellerWorkV3CaseDetails => 'Детали дела';

  @override
  String get sellerWorkV3CaseOrder => 'Связанный заказ';

  @override
  String get sellerWorkV3CaseOrderSummary => 'История статусов и следующий шаг';

  @override
  String sellerWorkV3CaseMoveLead(String status) {
    return 'Статус заказа изменится на «$status».';
  }

  @override
  String get sellerWorkV3NextStep => 'Что дальше';

  @override
  String get sellerWorkV3CaseType => 'Тип дела';

  @override
  String get sellerWorkV3UrgentStepRequest => 'Запрос';

  @override
  String get sellerWorkV3UrgentStepMeeting => 'Время';

  @override
  String get sellerWorkV3UrgentStepWork => 'В работе';

  @override
  String get sellerWorkV3UrgentStepResult => 'Итог';

  @override
  String get sellerWorkV3DocStepNew => 'Новый';

  @override
  String get sellerWorkV3DocStepTaken => 'Взят';

  @override
  String get sellerWorkV3DocStepReady => 'Готов';

  @override
  String get sellerWorkV3DocStepSent => 'Выслан';

  @override
  String get sellerWorkV3DocEditorSend => 'Отправить этот документ';

  @override
  String get sellerWorkV3CaseTools => 'Заседания, задачи и файлы';

  @override
  String get sellerWorkV3CaseToolsSummary =>
      'Календарь, задачи и файлы по этому делу';

  @override
  String get sellerWorkV3CaseHearingAdd => 'Добавить судебное заседание';

  @override
  String get sellerWorkV3CaseTasks => 'Задачи по делу';

  @override
  String get settingsHubTitle => 'Настройки';

  @override
  String get settingsHubLead =>
      'Аккаунт, безопасность и приложение в одном месте.';

  @override
  String get settingsHubGroupAccount => 'Аккаунт';

  @override
  String get settingsHubGroupApp => 'Приложение';

  @override
  String get settingsHubGroupLegal => 'Правовая информация';

  @override
  String get settingsHubPersonalHint => 'Имя, телефон и e-mail';

  @override
  String get settingsHubOtpHint => 'Выберите, куда приходит код';

  @override
  String get settingsHubSessionsHint => 'Устройства, где выполнен вход';

  @override
  String get settingsHubNotificationsHint =>
      'Выберите, какие уведомления получать';

  @override
  String get settingsHubLegalHint => 'Условия, конфиденциальность и согласия';

  @override
  String get settingsHubPresence => 'Мой статус в сети';

  @override
  String get settingsHubPresenceOn =>
      'Собеседники видят, что вы в сети, и время последнего визита';

  @override
  String get settingsHubPresenceOff =>
      'Скрыто. Собеседники видят только примерное время';

  @override
  String get settingsHubPresenceFailed =>
      'Не удалось сохранить. Попробуйте ещё раз';

  @override
  String get settingsHubShake => 'Встряхнуть — сообщить об ошибке';

  @override
  String get settingsHubShakeOn =>
      'Встряхните телефон, чтобы отправить ошибку со снимком экрана';

  @override
  String get settingsHubShakeOff =>
      'Выключено. При встряхивании окно не появится';

  @override
  String get shakeReportTitle => 'Нашли ошибку?';

  @override
  String get shakeReportLead =>
      'Снимок экрана готов. Отметьте ошибку на снимке и напишите нам.';

  @override
  String get shakeReportWrite => 'Написать об ошибке';

  @override
  String get shakeReportMark => 'Отметить на снимке';

  @override
  String get shakeReportMarked => 'Отмечено';

  @override
  String get shakeReportHint =>
      'Это окно появляется, если встряхнуть телефон. Его можно отключить в настройках.';

  @override
  String get shareTargetTitle => 'Куда сохранить?';

  @override
  String get shareTargetScans => 'В «Мои сканы»';

  @override
  String get shareTargetFiles => 'В «Мои файлы»';

  @override
  String get shareTargetFilesHint => 'Рабочие файлы — выберите папку';

  @override
  String get shareTargetChatSeller => 'Отправить клиенту (чат)';

  @override
  String get shareTargetChatClient => 'Отправить в чат';

  @override
  String get shareTargetChatHint => 'Выберите чат, файл будет готов к отправке';

  @override
  String get shareIncomingTitle => 'Файл получен';

  @override
  String shareIncomingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count файлов',
      few: '$count файла',
      one: '$count файл',
    );
    return '$_temp0';
  }

  @override
  String get shareFolderBar => 'Выберите папку';

  @override
  String get shareUploadHere => 'Загрузить сюда';

  @override
  String get shareChatsBar => 'Выберите чат для отправки файла';

  @override
  String get shareCancel => 'Отмена';

  @override
  String get shareSignInFirst =>
      'Чтобы отправить файл, сначала войдите в аккаунт';

  @override
  String get sheetsReopenLabel => 'Комментарий';

  @override
  String get sheetsReopenHelp =>
      'Необязательно: напишите, что осталось нерешённым. Так оператор поможет быстрее.';

  @override
  String get sheetsReopenBusy => 'Открываем…';

  @override
  String get shellHome => 'Главная';

  @override
  String get shellChats => 'Сообщения';

  @override
  String get shellOrders => 'Заявки';

  @override
  String get shellProfile => 'Профиль';

  @override
  String get shellCabinet => 'Главная';

  @override
  String get shellRequests => 'Заказы';

  @override
  String get shellServices => 'Услуги';

  @override
  String get shellAiTab => 'AI';

  @override
  String get sosTitle => 'Срочная помощь';

  @override
  String get sosLead => 'Нажмите кнопку, и дежурный адвокат свяжется с вами.';

  @override
  String get sosCallNow => 'Позвонить сейчас';

  @override
  String sosCallFailed(String phone) {
    return 'Не удалось позвонить. Наберите номер вручную: $phone';
  }

  @override
  String get sosCatLabel => 'Тип ситуации';

  @override
  String get sosCatArrest => 'Задержание';

  @override
  String get sosCatPolice => 'Вызвала полиция';

  @override
  String get sosCatCourt => 'Судебный процесс';

  @override
  String get sosCatSearch => 'Обыск';

  @override
  String get sosCatContract => 'Срочный договор';

  @override
  String get sosCatOther => 'Другое';

  @override
  String get sosDescLabel => 'Кратко: что случилось?';

  @override
  String get sosDescHint => 'Опишите ситуацию в двух словах…';

  @override
  String get sosConnect => 'Связаться с дежурным адвокатом';

  @override
  String get sosConnectHint =>
      'После нажатия дежурный адвокат будет немедленно уведомлён.';

  @override
  String get sosConnecting => 'Соединяем…';

  @override
  String get sosConnectingSub => 'Ищем дежурного адвоката';

  @override
  String get sosConnectedTitle => 'Адвокат найден';

  @override
  String get sosDutyLawyer => 'Дежурный адвокат';

  @override
  String get sosDutyRole => 'Дежурная юридическая помощь';

  @override
  String get sosOpenChat => 'Открыть чат';

  @override
  String get sosSentTitle => 'Заявка принята';

  @override
  String get sosSentSub => 'Дежурный адвокат скоро свяжется с вами.';

  @override
  String get sosAgain => 'Отправить снова';

  @override
  String get sosFailedTitle => 'Не удалось отправить заявку';

  @override
  String get sosFailedHotline =>
      'Не теряйте время. Позвоните в наш колл-центр прямо сейчас.';

  @override
  String get sosUnavailable => 'Сервис срочных заявок сейчас недоступен.';

  @override
  String get sosEdit => 'Изменить данные';

  @override
  String get sosPlanLockedTitle =>
      'Срочная помощь — только в тарифе «Личный адвокат»';

  @override
  String get sosPlanLockedText =>
      'Чтобы пользоваться срочной помощью, оформите тариф «Личный адвокат».';

  @override
  String get sosPlanChooseHint =>
      'Как только тариф активируется, срочная помощь откроется здесь.';

  @override
  String get sosPlanSheetTitle =>
      'Эта услуга работает для тех, кто купил тариф «Личный адвокат»';

  @override
  String get sosPlanSheetText =>
      'Когда тариф активен, в экстренной ситуации вы связываетесь с дежурным адвокатом прямо с этой страницы.';

  @override
  String get sosPlanBuy => 'Купить тариф';

  @override
  String get sosLimitTitle => 'Минуты срочной помощи закончились';

  @override
  String sosLimitResetOn(String date) {
    return 'Минуты обновятся $date.';
  }

  @override
  String get sosLimitResetEvery =>
      'Минуты обновляются каждые 30 дней с начала тарифа.';

  @override
  String get sosLimitHotline =>
      'В срочной ситуации помощь можно получить по нашему телефону доверия.';

  @override
  String get sosHistoryTitle => 'Мои обращения';

  @override
  String get sosHistoryEmpty => 'Обращений пока нет.';

  @override
  String sosHistoryLawyer(String name) {
    return 'Адвокат: $name';
  }

  @override
  String get sosHistoryCancel => 'Отменить';

  @override
  String get sosHistoryCancelTitle => 'Отменить обращение?';

  @override
  String get sosHistoryCancelLead =>
      'Дежурный адвокат больше не свяжется с вами. При необходимости отправьте новое обращение.';

  @override
  String get sosHistoryCancelConfirm => 'Да, отменить';

  @override
  String get sosHistoryCancelled => 'Обращение отменено';

  @override
  String get sosHistoryNotCancellable =>
      'Это обращение уже завершено. Его нельзя отменить.';

  @override
  String get sosHistoryCancelForbidden => 'Нет прав отменить это обращение.';

  @override
  String get sosStatusRinging => 'Вызываем оператора';

  @override
  String get sosStatusAssigned => 'Адвокат назначен';

  @override
  String get sosStatusOnTheWay => 'Адвокат в пути';

  @override
  String get sosStatusArrived => 'Адвокат прибыл';

  @override
  String get sosStatusInProgress => 'В работе';

  @override
  String get sosStatusDone => 'Завершено';

  @override
  String get sosStatusCancelled => 'Отменено';

  @override
  String get sosStatusClosed => 'Закрыто';

  @override
  String get sosLiveSearching => 'Ищем адвоката';

  @override
  String get sosLiveTimer => 'С момента отправки';

  @override
  String get sosLiveBadge => 'На связи';

  @override
  String get sosLiveDone => 'Обращение завершено';

  @override
  String get supportTitle => 'Центр поддержки';

  @override
  String get supportNewChat => 'Новый чат';

  @override
  String get supportActiveSection => 'Активные чаты';

  @override
  String get supportClosedSection => 'Завершённые чаты';

  @override
  String get supportEmptyTitle => 'Вы ещё не писали оператору';

  @override
  String get supportEmptyText =>
      'Если появится вопрос, напишите оператору. Ответ появится здесь и в уведомлениях.';

  @override
  String get supportUnavailable =>
      'Служба поддержки временно недоступна. Попробуйте чуть позже.';

  @override
  String get supportUntitled => 'Чат с оператором';

  @override
  String supportUnread(int count) {
    return 'Непрочитанные сообщения: $count';
  }

  @override
  String get supportTeamName => 'Поддержка Tezkor Himoya';

  @override
  String get supportOperatorSoon => 'Оператор скоро подключится';

  @override
  String get supportReplyFast => 'Обычно отвечаем быстро';

  @override
  String get supportWaitingNote =>
      'Оператор скоро подключится. Ответ появится в этом чате.';

  @override
  String get supportUrgent => 'Срочно';

  @override
  String get supportUrgentHint =>
      'Включите, если вопрос не терпит отлагательств';

  @override
  String supportOpened(String date) {
    return 'Открыт: $date';
  }

  @override
  String get supportStatusAiHandling => 'Отвечает AI';

  @override
  String get supportStatusWaitingOperator => 'Ожидает оператора';

  @override
  String get supportStatusClaimed => 'Оператор подключён';

  @override
  String get supportStatusTransferred => 'Передано';

  @override
  String get supportStatusWaitingConfirm => 'Ждёт подтверждения';

  @override
  String get supportStatusReopened => 'Открыто заново';

  @override
  String get supportStatusClosed => 'Завершён';

  @override
  String get supportStatusResolved => 'Решён';

  @override
  String get supportStatusCancelled => 'Отменён';

  @override
  String get supportStatusInProgress => 'В работе';

  @override
  String get supportStatusOpen => 'Открыт';

  @override
  String get supportStatusNew => 'Новый';

  @override
  String get supportCategoryGeneral => 'Общее';

  @override
  String get supportCategorySubscription => 'Тариф / подписка';

  @override
  String get supportCategoryPayment => 'Оплата';

  @override
  String get supportCategoryMarketplace => 'Поиск адвоката';

  @override
  String get supportCategoryDocuments => 'Документы';

  @override
  String get supportCategoryUrgent => 'Срочный адвокат';

  @override
  String get supportCategoryAccount => 'Аккаунт';

  @override
  String get supportCategoryTechnical => 'Техническая проблема';

  @override
  String get supportRoleOperator => 'Оператор';

  @override
  String get supportRoleAi => 'AI-инструктор';

  @override
  String get supportRoleSystem => 'Система';

  @override
  String get supportRoleManager => 'Менеджер';

  @override
  String get supportRoleAdmin => 'Админ';

  @override
  String get supportRoleSales => 'Отдел продаж';

  @override
  String get supportNewLead =>
      'Опишите проблему. Оператор ответит в этом чате.';

  @override
  String get supportFieldCategory => 'О чём вопрос?';

  @override
  String get supportCategoryAuto => 'Определить по тексту';

  @override
  String get supportCategoryAutoHint =>
      'Если не выберете тему, определим её по тексту.';

  @override
  String supportCategoryDetected(String topic) {
    return 'Тема определена по тексту: $topic';
  }

  @override
  String get supportFieldMessage => 'Коротко опишите проблему';

  @override
  String get supportMessageHint =>
      'Например: не проходит оплата при покупке тарифа';

  @override
  String supportMessageTooShort(int min) {
    return 'Напишите хотя бы $min символа';
  }

  @override
  String get supportSubmit => 'Начать чат';

  @override
  String supportCreated(String id) {
    return 'Чат открыт: $id';
  }

  @override
  String get supportCreatedPlain => 'Чат открыт';

  @override
  String get supportProcessText => 'Передаём ваше обращение оператору.';

  @override
  String get supportDoneTitle => 'Обращение отправлено';

  @override
  String supportDoneText(String id) {
    return 'Номер обращения: $id. Ответ оператора появится в этом чате.';
  }

  @override
  String get supportDoneTextPlain => 'Ответ оператора появится в этом чате.';

  @override
  String get supportFbProcessText => 'Передаём ваш отзыв команде.';

  @override
  String supportFbDoneText(String id) {
    return 'Номер обращения: $id. Мы рассмотрим его и ответим.';
  }

  @override
  String get supportFbDoneTextPlain => 'Мы рассмотрим его и ответим.';

  @override
  String get supportLoadOlder => 'Предыдущие сообщения';

  @override
  String get supportNoMessages => 'Сообщений пока нет';

  @override
  String get supportNoMessagesText =>
      'Напишите вопрос. Оператор ответит в этом чате.';

  @override
  String get supportComposerHint => 'Напишите сообщение…';

  @override
  String get supportToday => 'Сегодня';

  @override
  String get supportYesterday => 'Вчера';

  @override
  String get supportClosedTitle => 'Чат завершён';

  @override
  String supportClosedAt(String date) {
    return 'Завершён: $date';
  }

  @override
  String get supportResolution => 'Итог';

  @override
  String get supportNoResolution => 'Оператор не оставил итог.';

  @override
  String get supportReopen => 'Открыть снова';

  @override
  String get supportReopenReason => 'Что осталось нерешённым? (необязательно)';

  @override
  String get supportReopenHint => 'Например: оплата всё ещё не проходит';

  @override
  String get supportReopenDo => 'Открыть чат снова';

  @override
  String get supportReopened => 'Чат снова открыт. Можете написать оператору';

  @override
  String get supportReadOnly =>
      'Этот чат не ваш. Его можно только просматривать.';

  @override
  String get supportMissingTitle => 'Чат не найден';

  @override
  String get supportMissingText => 'Этот чат удалён или недоступен вам.';

  @override
  String get supportFileUnavailable => 'Этот файл нельзя открыть в приложении.';

  @override
  String get supportLiveHeadline => 'Поддержка';

  @override
  String get supportLiveStepSent => 'Отправлено';

  @override
  String get supportLiveStepOperator => 'Оператор на связи';

  @override
  String get supportLiveStepResolved => 'Решено';

  @override
  String get supportLiveWaiting => 'Ожидаем оператора';

  @override
  String get supportLiveWaitingTimer => 'ожидание';

  @override
  String get supportLiveAi => 'Отвечает AI-помощник';

  @override
  String get supportLiveClaimed => 'Оператор подключился';

  @override
  String get supportLiveTransferred => 'Передано другому оператору';

  @override
  String get supportLiveReplied => 'Оператор ответил';

  @override
  String get supportLiveConfirm => 'Подтвердите решение';

  @override
  String get supportLiveClosed => 'Обращение завершено';

  @override
  String get supportCallCenter => 'Колл-центр';

  @override
  String get supportHoursOpen => 'Сейчас рабочее время';

  @override
  String get supportHoursClosed => 'Сейчас нерабочее время';

  @override
  String get supportHoursDayOff => 'Сегодня выходной';

  @override
  String supportHoursSchedule(String days, String start, String end) {
    return '$days, $start–$end (время Ташкента)';
  }

  @override
  String get supportDayMon => 'Пн';

  @override
  String get supportDayTue => 'Вт';

  @override
  String get supportDayWed => 'Ср';

  @override
  String get supportDayThu => 'Чт';

  @override
  String get supportDayFri => 'Пт';

  @override
  String get supportDaySat => 'Сб';

  @override
  String get supportDaySun => 'Вс';

  @override
  String get supportCallUs => 'Позвонить';

  @override
  String get supportCallUsFailed =>
      'Не удалось начать звонок. Наберите номер вручную.';

  @override
  String get supportSearchHint => 'Поиск по обращениям';

  @override
  String get supportSearchClear => 'Очистить поиск';

  @override
  String get supportSearchEmptyTitle => 'Подходящих обращений нет';

  @override
  String get supportSearchEmptyText =>
      'Попробуйте другое слово или очистите поиск.';

  @override
  String get supportCallIncoming => 'Входящий звонок';

  @override
  String get supportCallAudio => 'Оператор звонит (аудио)';

  @override
  String get supportCallVideo => 'Оператор звонит (видео)';

  @override
  String get supportCallJoin => 'Присоединиться';

  @override
  String get supportCallDismiss => 'Закрыть';

  @override
  String get supportCallJoinFailed =>
      'Не удалось подключиться к звонку. Попробуйте ещё раз.';

  @override
  String get supportFbTitle => 'Ошибки и предложения';

  @override
  String get supportFbHeading => 'Сообщить об ошибке или предложить идею';

  @override
  String get supportFbLead =>
      'Если что-то работает не так или у вас есть идея — напишите. Каждому обращению присваивается номер, ответ придёт в раздел поддержки.';

  @override
  String get supportFbKind => 'Тип обращения';

  @override
  String get supportFbKindBug => 'Ошибка';

  @override
  String get supportFbKindBugSub => 'Что-то не работает';

  @override
  String get supportFbKindIdea => 'Предложение';

  @override
  String get supportFbKindIdeaSub => 'Новая идея или улучшение';

  @override
  String get supportFbKindOther => 'Другое';

  @override
  String get supportFbKindOtherSub => 'Вопрос или мнение';

  @override
  String get supportFbSection => 'Какой раздел?';

  @override
  String get supportFbSubject => 'Кратко о проблеме';

  @override
  String get supportFbSubjectHint => 'Например: не открывается страница оплаты';

  @override
  String get supportFbDetails => 'Опишите подробно';

  @override
  String get supportFbDetailsHint =>
      'Что вы сделали, что ожидали и что произошло?';

  @override
  String get supportFbNeedSubject => 'Укажите тему (не менее 3 символов)';

  @override
  String get supportFbNeedDetails => 'Опишите подробнее (не менее 10 символов)';

  @override
  String get supportFbShot => 'Скриншот (необязательно)';

  @override
  String get supportFbShotPick => 'Прикрепите изображение';

  @override
  String get supportFbShotHint =>
      'Выберите из галереи. Изображение будет сжато.';

  @override
  String get supportFbShotChoose => 'Выбрать';

  @override
  String get supportFbShotRemove => 'Удалить';

  @override
  String get supportFbShotBadType =>
      'Не удалось открыть изображение. Выберите другое.';

  @override
  String get supportFbShotTooBig =>
      'Изображение слишком большое (больше 20 МБ).';

  @override
  String get supportFbNotify => 'Уведомить, когда ответ будет готов';

  @override
  String get supportFbEta => 'Обычно отвечаем в течение 1 рабочего дня.';

  @override
  String get supportFbSend => 'Отправить';

  @override
  String get supportFbClear => 'Очистить';

  @override
  String supportFbSent(String id) {
    return 'Обращение отправлено: $id';
  }

  @override
  String get supportFbSentPlain => 'Обращение отправлено';

  @override
  String get supportFbList => 'Отправленные обращения';

  @override
  String get supportFbListEmpty => 'Вы ещё не отправляли обращений';

  @override
  String get supportFbListEmptyText =>
      'После отправки здесь появятся статус и ответ.';

  @override
  String get supportFbListError => 'Не удалось загрузить обращения';

  @override
  String get supportFbInReview => 'На рассмотрении';

  @override
  String get supportFbResolved => 'Решено';

  @override
  String get supportFbTipsTitle => 'Как написать хорошее обращение';

  @override
  String get supportFbTip1 => 'Укажите страницу и кнопку, которую нажали.';

  @override
  String get supportFbTip2 =>
      'Разделите ожидаемый результат и то, что произошло.';

  @override
  String get supportFbTip3 =>
      'По возможности приложите скриншот. Так мы решим быстрее.';

  @override
  String get supportFbModDashboard => 'Главная';

  @override
  String get supportFbModSos => 'Срочная помощь';

  @override
  String get supportFbModUrgent => 'Дежурный адвокат';

  @override
  String get supportFbModUrgentSeller => 'Срочные запросы';

  @override
  String get supportFbModServices => 'Услуги';

  @override
  String get supportFbModServicesSeller => 'Мои услуги';

  @override
  String get supportFbModLawyers => 'Специалисты';

  @override
  String get supportFbModAi => 'TH AI';

  @override
  String get supportFbModWorks => 'Мои дела';

  @override
  String get supportFbModOrders => 'Заказы';

  @override
  String get supportFbModDocRequests => 'Мои юридические документы';

  @override
  String get supportFbModDocRequestsSeller => 'Запросы документов';

  @override
  String get supportFbModMessages => 'Сообщения';

  @override
  String get supportFbModPlans => 'Тарифы';

  @override
  String get supportFbModSupport => 'Поддержка';

  @override
  String get supportFbModProfile => 'Профиль';

  @override
  String get supportFbModNewOrders => 'Новые заказы';

  @override
  String get supportFbModCases => 'Мои дела';

  @override
  String get supportFbModClients => 'Клиенты';

  @override
  String get supportFbModCalendar => 'Календарь';

  @override
  String get supportFbModTasks => 'Задачи';

  @override
  String get supportFbModFiles => 'Файлы';

  @override
  String get supportFbModOrganization => 'Организация';

  @override
  String get supportFbModDocuments => 'Документы';

  @override
  String get supportFbModMeetings => 'Встречи';

  @override
  String get supportFbModReferrals => 'Пригласить';

  @override
  String get supportHelpTooltip => 'Помощь';

  @override
  String get supportHelpTitle => 'Что-то непонятно?';

  @override
  String get supportHelpLead =>
      'Оператор ответит на ваш вопрос по этой странице.';

  @override
  String get supportHelpOperator => 'Связаться с оператором';

  @override
  String get supportHelpFeedback => 'Сообщить об ошибке или идее';

  @override
  String get tasksTitle => 'Мои задачи';

  @override
  String get tasksAdd => 'Добавить задачу';

  @override
  String get tasksFilterToday => 'Сегодня';

  @override
  String get tasksStageTodo => 'К выполнению';

  @override
  String get tasksStageDoing => 'В работе';

  @override
  String get tasksStageReview => 'На проверке';

  @override
  String get tasksStageDone => 'Готово';

  @override
  String get tasksSearchHint => 'Задача, дело или описание';

  @override
  String get tasksOnlyOpen => 'Только невыполненные';

  @override
  String get tasksEmptyTitle => 'Нет задач';

  @override
  String get tasksEmptyText => 'Новые задачи появятся здесь.';

  @override
  String get tasksEmptyToday => 'На сегодня ничего';

  @override
  String get tasksEmptyTodo => 'Нечего делать';

  @override
  String get tasksEmptyDoing => 'Ничего в работе';

  @override
  String get tasksEmptyReview => 'Ничего на проверке';

  @override
  String get tasksEmptyDone => 'Выполненных пока нет';

  @override
  String get tasksPriorityHigh => 'Высокий';

  @override
  String get tasksPriorityMedium => 'Средний';

  @override
  String get tasksPriorityLow => 'Низкий';

  @override
  String get tasksPriorityHighTag => 'Высокий приоритет';

  @override
  String get tasksPriorityMediumTag => 'Средний приоритет';

  @override
  String get tasksPriorityLowTag => 'Низкий приоритет';

  @override
  String tasksDue(String date) {
    return 'Срок: $date';
  }

  @override
  String get tasksDueToday => 'Срок: сегодня';

  @override
  String tasksOverdue(String date) {
    return 'Просрочено · $date';
  }

  @override
  String tasksChecklistCount(int done, int total) {
    return 'Список $done/$total';
  }

  @override
  String get tasksBlocked => 'Заблокирована';

  @override
  String get tasksBlockedHint => 'Ждёт кого-то или чего-то';

  @override
  String get tasksActionStart => 'Начать';

  @override
  String get tasksActionToReview => 'На проверку';

  @override
  String get tasksActionDone => 'Выполнено';

  @override
  String tasksActionBack(String stage) {
    return 'Вернуть в «$stage»';
  }

  @override
  String get tasksActionBlock => 'Блокировать';

  @override
  String get tasksActionUnblock => 'Продолжить';

  @override
  String get tasksMore => 'Другие действия';

  @override
  String get tasksDeleteTitle => 'Удалить задачу?';

  @override
  String tasksDeleteText(String title) {
    return 'Задача «$title» будет удалена.';
  }

  @override
  String get tasksDeleted => 'Задача удалена';

  @override
  String get tasksDeleteFailed => 'Задача не удалена';

  @override
  String get tasksMoveFailed => 'Статус задачи не изменён';

  @override
  String get tasksCheckFailed => 'Пункт не отмечен';

  @override
  String get tasksForbidden => 'Нет прав изменять эти задачи.';

  @override
  String get tasksReadOnlyTitle => 'Только просмотр';

  @override
  String tasksCaseFilter(String title) {
    return 'Дело: $title';
  }

  @override
  String get tasksCaseFilterOff => 'Все задачи';

  @override
  String get tasksCaseSelected => 'Выбранное дело';

  @override
  String get tasksFormNew => 'Новая задача';

  @override
  String get tasksFormEdit => 'Изменить задачу';

  @override
  String get tasksGroupTask => 'Задача';

  @override
  String get tasksGroupCase => 'Дело';

  @override
  String get tasksGroupDetails => 'Описание';

  @override
  String get tasksGroupChecklist => 'Чек-лист';

  @override
  String get tasksFieldTitle => 'Название';

  @override
  String get tasksFieldTitleHint => 'Что нужно сделать';

  @override
  String get tasksFieldPriority => 'Приоритет';

  @override
  String get tasksFieldDue => 'Срок';

  @override
  String get tasksDueNone => 'Не задан';

  @override
  String get tasksFieldCase => 'Название дела';

  @override
  String get tasksFieldCaseHint => 'К какому делу относится (необязательно)';

  @override
  String get tasksCasePick => 'Выбрать из моих дел';

  @override
  String get tasksCaseSheet => 'Выберите дело';

  @override
  String get tasksCaseLinked => 'Из моих дел';

  @override
  String get tasksCaseUnlink => 'Отвязать дело';

  @override
  String get tasksCasesFailed => 'Не удалось загрузить список дел';

  @override
  String get tasksFieldDescriptionHint => 'Дополнительная информация';

  @override
  String get tasksChecklistHint => 'Текст пункта';

  @override
  String get tasksChecklistAdd => 'Добавить пункт';

  @override
  String get tasksChecklistRemove => 'Удалить пункт';

  @override
  String get tasksChecklistDone => 'Выполнен';

  @override
  String get tasksCreated => 'Задача добавлена';

  @override
  String get tasksSaved => 'Задача сохранена';

  @override
  String get tasksErrTitle => 'Введите название задачи';

  @override
  String get tasksDetailTitle => 'Задача';

  @override
  String tasksCreatedAt(String date) {
    return 'Создана: $date';
  }

  @override
  String tasksUpdatedAt(String date) {
    return 'Обновлена: $date';
  }

  @override
  String get tasksOpenCase => 'Открыть дело';

  @override
  String tasksMovedTo(String stage) {
    return 'Перемещено в «$stage»';
  }

  @override
  String get tasksFilterAll => 'Все';

  @override
  String get tasksFormNewLead =>
      'Напишите, что нужно сделать и к какому сроку.';

  @override
  String get tasksDueTomorrow => 'Завтра';

  @override
  String get tasksDueIn3Days => 'Через 3 дня';

  @override
  String get tasksDueInWeek => 'Через неделю';

  @override
  String get tasksDueNoDate => 'Без срока';

  @override
  String get tasksDueOther => 'Другая дата';

  @override
  String get tasksChecklistCaption =>
      'Разбейте большую работу на небольшие пункты.';

  @override
  String get tasksEmptyLead =>
      'Добавьте первую задачу. Здесь вся ваша работа будет в порядке.';

  @override
  String get tasksEmptyHow => 'Как это работает?';

  @override
  String get tasksCaseScope => 'Задачи этого дела';

  @override
  String tasksStageTrack(String stage) {
    return 'Этап задачи: $stage';
  }

  @override
  String get tasksFieldClient => 'Клиент';

  @override
  String get tasksClientPick => 'Выберите клиента';

  @override
  String get tasksClientSheet => 'Выберите клиента';

  @override
  String get tasksClientUnnamed => 'Клиент без имени';

  @override
  String get tasksClientClear => 'Убрать клиента';

  @override
  String get tasksFilterOverdue => 'Просрочено';

  @override
  String get tasksEmptyOverdue => 'Просроченных задач нет. Всё вовремя!';

  @override
  String get tasksDueTodayShort => 'Сегодня';

  @override
  String get tasksDueTomorrowShort => 'Завтра';

  @override
  String get tasksTimeOverdue => 'Просрочено';

  @override
  String get tasksTimeToday => 'Сегодня';

  @override
  String get tasksTimeWeek => 'На этой неделе';

  @override
  String get tasksTimeLater => 'Позже';

  @override
  String get tasksTimeNoDue => 'Без срока';

  @override
  String get tasksNewTask => 'Новая задача';

  @override
  String get tasksClientScope => 'Задачи этого клиента';

  @override
  String get tasksPriorityHighHint => 'Делается в первую очередь';

  @override
  String get tasksPriorityMediumHint => 'В обычном порядке';

  @override
  String get tasksPriorityLowHint => 'Когда будет время';

  @override
  String get tasksIntroHelp => 'Как работают задачи';

  @override
  String get tasksIntroTitle => 'Это ваш рабочий блокнот';

  @override
  String get tasksIntroText =>
      'Здесь вы записываете, что нужно сделать по каждому делу. Я коротко всё покажу.';

  @override
  String get tasksIntroGives => 'Что это вам даёт:';

  @override
  String get tasksIntroMemoryTitle => 'Ничего не забудется';

  @override
  String get tasksIntroMemoryText =>
      'Сбор документов, звонки и подготовка к суду собраны в одном месте.';

  @override
  String get tasksIntroDeadlineTitle => 'Сроки всегда на виду';

  @override
  String get tasksIntroDeadlineText =>
      'Просроченная задача становится красной и стоит в начале списка.';

  @override
  String get tasksIntroCaseTitle => 'Порядок в каждом деле';

  @override
  String get tasksIntroCaseText =>
      'Привяжите задачу к делу. Со страницы дела откроются его задачи.';

  @override
  String get tasksIntroStagesTitle => 'Четыре этапа';

  @override
  String get tasksIntroStagesText =>
      'К выполнению, В работе, На проверке и Готово. Задача переходит на следующий этап одной кнопкой.';

  @override
  String get tasksIntroStart => 'Покажите';

  @override
  String get tasksIntroNext => 'Дальше';

  @override
  String get tasksIntroDone => 'Понятно';

  @override
  String get tasksIntroStepAdd =>
      'Новую задачу добавляют этой кнопкой. Укажите название, срок и важность. Задачу можно привязать к делу и разбить на пункты.';

  @override
  String get tasksIntroStepStages =>
      'Каждая задача проходит четыре этапа: К выполнению, В работе, На проверке и Готово. В «Сегодня» собраны задачи на сегодня и просроченные.';

  @override
  String get tasksIntroStepMove =>
      'Эта кнопка переводит задачу на следующий этап. Через три точки на карточке её можно вернуть назад, приостановить или изменить.';

  @override
  String get tasksIntroStepHelp =>
      'Это объяснение всегда можно открыть снова этой кнопкой.';

  @override
  String get transcriptQueued => 'В очереди';

  @override
  String get transcriptProcessing => 'Идёт расшифровка';

  @override
  String get transcriptLongNote =>
      'Длинная запись может обрабатываться несколько минут. Приложение можно закрыть. Мы сообщим, когда текст будет готов.';

  @override
  String get transcriptMachineNote => 'Автоматический текст. Возможны ошибки.';

  @override
  String get transcriptNoSpeech => 'В записи не найдена речь.';

  @override
  String get transcriptErrUnreadable =>
      'Запись повреждена или её формат не поддерживается.';

  @override
  String get transcriptErrTooLong =>
      'Запись слишком длинная. Расшифровываются записи до 4 часов.';

  @override
  String get transcriptErrMissing => 'Запись больше недоступна.';

  @override
  String get transcriptErrStale =>
      'Расшифровка заняла слишком много времени. Попробуйте ещё раз.';

  @override
  String get transcriptErrBusy => 'Сервис сейчас занят. Попробуйте чуть позже.';

  @override
  String get transcriptErrFailed =>
      'Не удалось расшифровать. Попробуйте ещё раз.';

  @override
  String get transcriptFailedTitle => 'Не удалось расшифровать';

  @override
  String get transcriptCallTitle => 'Текст звонка';

  @override
  String get transcriptCallAction => 'Расшифровать';

  @override
  String get transcriptCallIntroTitle => 'Расшифровка записи звонка';

  @override
  String get transcriptCallIntroText =>
      'Текст готовит Tezkor Himoya. Клиент этот текст не видит.';

  @override
  String get transcriptErrInProgress =>
      'Расшифровать можно после остановки записи.';

  @override
  String get transcriptBlockInProgressTitle => 'Запись ещё идёт';

  @override
  String get transcriptErrNotStored => 'Проверьте снова чуть позже.';

  @override
  String get transcriptBlockNotStoredTitle => 'Запись ещё отправляется';

  @override
  String get transcriptErrForbidden =>
      'Текст звонка доступен только адвокатам и юристам.';

  @override
  String get transcriptErrNotParticipant => 'Вы не участник этого звонка.';

  @override
  String get transcriptBlockDeniedTitle => 'Нет доступа';

  @override
  String get transcriptErrCallNotFound => 'Звонок не найден.';

  @override
  String get transcriptBlockNotFoundTitle => 'Звонок не найден';

  @override
  String get transcriptRecheck => 'Проверить снова';

  @override
  String get transcriptCopy => 'Копировать';

  @override
  String get transcriptCopied => 'Текст скопирован';

  @override
  String get transcriptShare => 'Поделиться';

  @override
  String get transcriptLangNameUz => 'Узбекский';

  @override
  String get transcriptLangNameUzCyrl => 'Узбекский (кириллица)';

  @override
  String get transcriptLangNameRu => 'Русский';

  @override
  String transcriptSegmentA11y(String time, String text) {
    return '$time: $text';
  }

  @override
  String get urgentTitle => 'Срочный дежурный адвокат';

  @override
  String get urgentHeroTitle => 'Дежурный адвокат всегда на связи';

  @override
  String get urgentMetaMinutes => 'Встреча';

  @override
  String get urgentMetaFree => 'Бесплатное продление';

  @override
  String urgentMinutesN(int n) {
    return '$n мин';
  }

  @override
  String get urgentServicesTitle => 'Выберите услугу';

  @override
  String get urgentMine => 'Мои заявки';

  @override
  String get urgentKindVideo => 'Видеоконсультация с адвокатом';

  @override
  String get urgentKindExpress =>
      'Срочная юридическая консультация по видеосвязи';

  @override
  String get urgentKindDebt => 'Взыскание долга';

  @override
  String get urgentKindCyber => 'Помощь пострадавшим от кибератак';

  @override
  String get urgentKindTraffic => 'Консультация по ДТП';

  @override
  String get urgentKindChat => 'Консультация в чате';

  @override
  String get urgentKindSecondSingle => 'Второе мнение — один адвокат';

  @override
  String get urgentKindSecondGroup => 'Второе мнение — группа адвокатов';

  @override
  String get urgentKindLegacy => 'Срочная консультация';

  @override
  String get urgentGroupSecondOpinion => 'Второе мнение';

  @override
  String get urgentGroupVideo => 'Видеоконсультация с адвокатом';

  @override
  String get urgentChVideo => 'Видео';

  @override
  String get urgentChChat => 'Чат';

  @override
  String get urgentChAudio => 'Аудио';

  @override
  String get urgentDeliveryPool =>
      'Заявка встанет в очередь. Её возьмёт свободный дежурный адвокат.';

  @override
  String get urgentFormLead => 'Заявка уйдёт свободному дежурному адвокату.';

  @override
  String get urgentChannel => 'Формат связи';

  @override
  String get urgentLawyerCount => 'Количество адвокатов';

  @override
  String urgentLawyerRange(int min, int max) {
    return 'от $min до $max';
  }

  @override
  String get urgentLess => 'Уменьшить';

  @override
  String get urgentMore => 'Увеличить';

  @override
  String get urgentNeedPh => 'Что произошло и какая помощь нужна?';

  @override
  String urgentMissNeed(int n) {
    return 'Опишите проблему минимум $n символами';
  }

  @override
  String get urgentMeetingLen => 'Длительность встречи';

  @override
  String get urgentNextGroup =>
      'Мы подберём адвокатов под ваше дело. Когда назначим время встречи, сообщим вам.';

  @override
  String get urgentOnDuty =>
      'Если есть свободный дежурный адвокат, соединим сразу.';

  @override
  String get urgentFilesInChat =>
      'Файлы и голосовые сообщения отправляются в чате после того, как адвокат возьмёт заявку.';

  @override
  String get urgentTotal => 'Итого';

  @override
  String get urgentSubmit => 'Отправить заявку';

  @override
  String get urgentSent => 'Заявка отправлена';

  @override
  String get urgentCtaSingleOpinion => 'Получить мнение одного адвоката';

  @override
  String get urgentBrowseServices => 'Смотреть услуги';

  @override
  String get urgentMissPick => 'Сначала выберите услугу';

  @override
  String get urgentMineEmpty => 'Заявок нет';

  @override
  String get urgentMineEmptyText =>
      'Выберите услугу и отправьте первую заявку.';

  @override
  String get urgentByOperator => 'Создан оператором';

  @override
  String get urgentCallCalling => 'Идёт вызов';

  @override
  String get urgentCallActive => 'Звонок идёт';

  @override
  String get urgentCallEnded => 'Звонок завершён';

  @override
  String get urgentOpenChat => 'Открыть чат';

  @override
  String get urgentJoinMeeting => 'Войти во встречу';

  @override
  String get urgentStatusOpenPool => 'В очереди';

  @override
  String get urgentStatusClaimed => 'Взято в работу';

  @override
  String get urgentStatusScheduled => 'Запланировано';

  @override
  String get urgentStatusInProgress => 'В работе';

  @override
  String get urgentStatusMeetingActive => 'Идёт встреча';

  @override
  String get urgentStatusCompleted => 'Завершено';

  @override
  String get urgentStatusCancelled => 'Отменено';

  @override
  String get urgentStatusExpired => 'Истекло';

  @override
  String get urgentResultTitle => 'Результат';

  @override
  String get urgentNextAction => 'Следующий шаг';

  @override
  String get urgentCancelledTitle => 'Отменено';

  @override
  String get urgentAttachments => 'Вложения';

  @override
  String get urgentVoiceMessage => 'Голосовое сообщение';

  @override
  String get urgentCancelRequest => 'Отменить заявку';

  @override
  String get urgentCancelConfirm => 'Да, отменить';

  @override
  String get urgentCancelDefaultReason => 'Клиент отменил';

  @override
  String urgentLawyersN(int n) {
    return 'Адвокатов: $n';
  }

  @override
  String get urgentPrice => 'Цена';

  @override
  String get urgentRateTitle => 'Оцените работу';

  @override
  String get urgentRateLead =>
      'Оставить оценку можно в течение 15 минут после завершения.';

  @override
  String urgentRateLeft(String time) {
    return 'Осталось $time';
  }

  @override
  String urgentRateStar(int n) {
    return 'Оценка: $n';
  }

  @override
  String get urgentRateW1 => 'Плохо';

  @override
  String get urgentRateW2 => 'Так себе';

  @override
  String get urgentRateW3 => 'Хорошо';

  @override
  String get urgentRateW4 => 'Очень хорошо';

  @override
  String get urgentRateW5 => 'Отлично';

  @override
  String get urgentRateLowTitle => 'Что пошло не так?';

  @override
  String get urgentRateLowPh => 'Что не понравилось? Напишите коротко.';

  @override
  String get urgentRateLowHint =>
      'С такой оценкой жалоба уйдёт в колл-центр, и оператор её рассмотрит.';

  @override
  String get urgentRateSubmit => 'Отправить оценку';

  @override
  String get urgentRateThanks => 'Спасибо за оценку';

  @override
  String urgentRateGiven(int n) {
    return 'Вы поставили $n';
  }

  @override
  String get urgentRateClosedTitle => 'Окно оценки закрыто';

  @override
  String get urgentRateClosedText =>
      '15 минут на оценку прошли. Оценить эту работу уже нельзя.';

  @override
  String get urgentRateCommentHint => 'Ваше мнение об адвокате';

  @override
  String get urgentReqTitle => 'Заявка';

  @override
  String urgentReqSentAt(String date) {
    return 'Отправлена: $date';
  }

  @override
  String get urgentReqWaitTime => 'Время ожидания';

  @override
  String get urgentReqDetails => 'Детали заявки';

  @override
  String get urgentReqAudioCall => 'Аудиозвонок';

  @override
  String get urgentReqMeetingAt => 'Время встречи';

  @override
  String get urgentReqHistory => 'История заявки';

  @override
  String get urgentReqV3SearchingCall =>
      'Адвокат позвонит, как только освободится';

  @override
  String get urgentReqV3SearchingQueue =>
      'Сообщим, как только заявку возьмёт свободный дежурный адвокат';

  @override
  String get urgentCancelTitle => 'Отменить заявку?';

  @override
  String get urgentCancelLead =>
      'Заявка будет закрыта. При необходимости новую можно отправить в любое время.';

  @override
  String get urgentCancelReason => 'Причина';

  @override
  String get urgentCancelHint =>
      'Если помощь больше не нужна, заявку можно отменить.';

  @override
  String get urgentCancelNotAllowed => 'Эту заявку уже нельзя отменить.';

  @override
  String urgentCancelReasonLine(String reason) {
    return 'Причина: $reason';
  }

  @override
  String get urgentComplaintSent => 'Ваша жалоба отправлена в колл-центр';

  @override
  String get urgentCallFailed =>
      'Не удалось подключиться к звонку. Заявка создана. Её статус виден здесь.';

  @override
  String urgentPriceFrom(String price) {
    return 'от $price';
  }

  @override
  String get urgentActiveTitle => 'Активные заявки';

  @override
  String get urgentSeeAll => 'Все';

  @override
  String get urgentHowTitle => 'Как это работает';

  @override
  String get urgentNewRequest => 'Новая заявка';

  @override
  String get urgentChatWritten => 'Переписка';

  @override
  String get urgentModeQueue => 'Через очередь';

  @override
  String get urgentStepSent => 'Отправлена';

  @override
  String get urgentStepAccepted => 'Принята';

  @override
  String get urgentStepConsult => 'Консультация';

  @override
  String get urgentStepDone => 'Завершена';

  @override
  String get urgentHeadOpenPool => 'Ищем адвоката';

  @override
  String get urgentHintBackToPool =>
      'Заявка вернулась в очередь. Сообщим, как только её возьмёт свободный дежурный адвокат.';

  @override
  String get urgentHeadCallCancelled => 'Звонок отменён';

  @override
  String get urgentHeadUnanswered => 'Адвокат не ответил';

  @override
  String get urgentHeadClaimed => 'Адвокат принял заявку';

  @override
  String get urgentHintClaimed => 'Адвокат скоро свяжется с вами.';

  @override
  String get urgentHeadScheduled => 'Встреча назначена';

  @override
  String urgentHintScheduled(String when) {
    return 'Время встречи: $when';
  }

  @override
  String get urgentHeadInProgress => 'Адвокат работает над заявкой';

  @override
  String get urgentHintInProgress => 'Новости появятся здесь и в чате.';

  @override
  String get urgentHeadMeeting => 'Встреча началась';

  @override
  String get urgentHintMeeting => 'Адвокат ждёт вас. Подключайтесь.';

  @override
  String get urgentHeadCompleted => 'Заявка завершена';

  @override
  String get urgentHeadCancelled => 'Заявка отменена';

  @override
  String get urgentHintCancelled =>
      'При необходимости отправьте новую заявку в любое время.';

  @override
  String get urgentHeadExpired => 'Срок заявки истёк';

  @override
  String get urgentHintExpired =>
      'Заявку не успели принять. Пожалуйста, отправьте новую.';

  @override
  String get urgentOnDutyLawyer => 'Дежурный адвокат';

  @override
  String get urgentYourRequest => 'Ваша заявка';

  @override
  String get urgentLiveHeadline => 'Срочный адвокат';

  @override
  String get urgentLiveSearching => 'Ищем адвоката';

  @override
  String get urgentLiveQueued => 'Ждём дежурного адвоката';

  @override
  String get urgentLiveWaiting => 'ожидание';

  @override
  String get urgentLiveAssigned => 'Адвокат назначен';

  @override
  String urgentLiveContactSoon(String name) {
    return '$name скоро свяжется с вами';
  }

  @override
  String get urgentLiveScheduled => 'Встреча назначена';

  @override
  String urgentLiveScheduledAt(String time) {
    return 'Встреча в $time';
  }

  @override
  String get urgentLiveLeft => 'осталось';

  @override
  String get urgentLiveInProgress => 'Идёт консультация';

  @override
  String get urgentLiveDone => 'Консультация завершена';

  @override
  String get urgentLiveRateHint => 'Не забудьте оценить адвоката';

  @override
  String get urgentLiveCancelled => 'Заявка отменена';

  @override
  String get urgentLiveExpired => 'Срок заявки истёк';

  @override
  String get urgentLiveTimeCame => 'Время встречи пришло';

  @override
  String get urgentLiveEnter => 'Войти';

  @override
  String urgentLiveSoon(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'До встречи $minutes минут',
      few: 'До встречи $minutes минуты',
      one: 'До встречи $minutes минута',
    );
    return '$_temp0';
  }

  @override
  String urgentLiveRateBy(String time) {
    return 'Оцените адвоката до $time';
  }

  @override
  String get urgentDutyMark => 'Дежурный адвокат';

  @override
  String get urgentTrackRequest => 'Заявка';

  @override
  String get urgentTrackLawyer => 'Адвокат';

  @override
  String get urgentTrackWork => 'В работе';

  @override
  String get urgentTrackResult => 'Готово';

  @override
  String get urgentCardLawyers => 'Адвокаты';

  @override
  String get urgentFilterAll => 'Все';

  @override
  String get urgentFilterActive => 'Активные';

  @override
  String get urgentFilterDone => 'Завершённые';

  @override
  String urgentListRate(String time) {
    return 'Оценить · осталось $time';
  }

  @override
  String get urgentListDone => 'Завершена';

  @override
  String get urgentListRated => 'Оценена';

  @override
  String get urgentListCancelled => 'Отменена';

  @override
  String get urgentListExpired => 'Истекла';

  @override
  String get urgentListEmptyTab => 'В этом разделе заявок нет';

  @override
  String get urgentLandingBadge => '24/7';

  @override
  String get urgentLandingBannerTitle => 'Адвокат поможет в любое время';

  @override
  String get urgentLandingBannerText =>
      'Общайтесь по видео, голосом или в чате.';

  @override
  String get urgentLandingNoServices => 'Пока нет услуг';

  @override
  String get urgentKindMetaChat => 'письменно';

  @override
  String get urgentKindAudioNote =>
      'Внизу выберите аудио- или видеозвонок. При видеозвонке камера включится, как только адвокат ответит.';

  @override
  String get urgentSituationDirHint => 'Можно выбрать несколько';

  @override
  String urgentSituationHelper(int n) {
    return 'Минимум $n символов. Файлы отправите адвокату в чате.';
  }

  @override
  String get urgentKindGroupLock =>
      'Группа доступна клиентам, которые уже получали услугу через Tezkor Himoya.';

  @override
  String get urgentServiceLeadExpress =>
      'Сразу соединим со свободным дежурным адвокатом';

  @override
  String get urgentServiceLeadTraffic => 'Поговорите с адвокатом о ДТП';

  @override
  String get urgentServiceLeadVideo =>
      'Адвокат проконсультирует вас на видеовстрече';

  @override
  String get urgentServiceLeadChat => 'Консультация с адвокатом в переписке';

  @override
  String get urgentServiceLeadSingle =>
      'Другой адвокат независимо оценит ваше дело';

  @override
  String get urgentServiceLeadGroup =>
      'Несколько адвокатов вместе разберут ваше дело';

  @override
  String get urgentServiceTerms => 'Цена и условия';

  @override
  String get urgentServicePerLawyer => 'Один адвокат';

  @override
  String urgentServiceFreeOnce(String minutes) {
    return '$minutes, один раз';
  }

  @override
  String get urgentServiceNextMinute => 'Каждая следующая минута';

  @override
  String get urgentServiceHow => 'Как проходит связь';

  @override
  String get urgentServiceHowCall => 'Аудио- или видеозвонок';

  @override
  String get urgentServiceHowVideo => 'Через очередь · видеовстреча';

  @override
  String get urgentServiceHowChat => 'Письменно · в защищённом чате';

  @override
  String get urgentServiceHowChoice => 'Через очередь · видео или чат';

  @override
  String get urgentServiceHowGroup => 'Время встречи назначим мы';

  @override
  String get urgentServiceQueuedCall =>
      'Если все заняты, заявка встанет в очередь, и адвокат сам вам позвонит.';

  @override
  String urgentServiceVideoMeeting(String duration) {
    return 'Видеовстреча длится $duration.';
  }

  @override
  String get urgentServiceChatHow =>
      'Вы переписываетесь с адвокатом в защищённом чате. Встреча не нужна.';

  @override
  String urgentServiceChoiceHow(String duration) {
    return 'Ниже выберите видео или чат. Видеовстреча длится $duration.';
  }

  @override
  String get urgentServiceDescribe => 'Коротко опишите ситуацию';

  @override
  String get urgentServiceConnect => 'Связаться с дежурным адвокатом';

  @override
  String get urgentCallAudio => 'Аудиозвонок';

  @override
  String get urgentCallVideo => 'Видеозвонок';

  @override
  String get urgentCallAudioShort => 'Аудио';

  @override
  String get urgentCallVideoShort => 'Видео';

  @override
  String get urgentConnectChat => 'Написать в чат';

  @override
  String get urgentAreaTitle => 'К какой сфере относится проблема?';

  @override
  String get urgentAreaHint =>
      'Выберите одну сферу. Если не знаете, выберите «Не знаю», оператор уточнит сам.';

  @override
  String get urgentAreaMiss => 'Выберите сферу';

  @override
  String get urgentAreaCriminal => 'Уголовные дела';

  @override
  String get urgentAreaCivil => 'Гражданские дела';

  @override
  String get urgentAreaFamily => 'Семейные дела';

  @override
  String get urgentAreaLabor => 'Трудовые споры';

  @override
  String get urgentAreaAdministrative => 'Административные дела';

  @override
  String get urgentAreaEconomic => 'Экономические дела';

  @override
  String get urgentAreaTax => 'Налоговые споры';

  @override
  String get urgentAreaRow => 'Сфера';

  @override
  String get urgentAreaBusiness => 'Предпринимательство и экономика';

  @override
  String get urgentAreaTaxCustoms => 'Налоги и таможня';

  @override
  String get urgentAreaTraffic => 'ДТП и дорожное движение';

  @override
  String get urgentAreaProperty => 'Недвижимость и земля';

  @override
  String get urgentAreaUnknown => 'Не знаю';

  @override
  String get urgentAreaSub => 'Что именно?';

  @override
  String get urgentAreaSubPick => 'Выберите';

  @override
  String get urgentAreaSubMiss => 'Уточните тему или выберите «Не знаю»';

  @override
  String get urgentAreaStale =>
      'Список направлений обновился. Выберите заново.';

  @override
  String get urgentAreaLoadFailed => 'Не удалось загрузить направления';

  @override
  String get urgentAreaClassifying => 'уточнит оператор';

  @override
  String get urgentTrafficTopic => 'Что случилось?';

  @override
  String get urgentTrafficTopicHint =>
      'Выберите вариант, ближе всего к вашей ситуации.';

  @override
  String get urgentNoDutyLawyer =>
      'Сейчас нет дежурного адвоката по этому направлению. Попробуйте чуть позже.';

  @override
  String get urgentGateTitle =>
      'Группа адвокатов — для тех, кто уже получал услугу';

  @override
  String get urgentGateText =>
      'Группа откроется после любой услуги адвоката или юриста через Tezkor Himoya.';

  @override
  String get urgentGateSingle =>
      'Сейчас можно получить мнение одного адвоката.';

  @override
  String get urgentDirectionsJinoiyHibsgaOlish => 'Задержание и арест';

  @override
  String get urgentDirectionsJinoiySurishtiruvTergov => 'Дознание и следствие';

  @override
  String get urgentDirectionsJinoiyEhtiyotChorasi =>
      'Мера пресечения (залог, домашний арест)';

  @override
  String get urgentDirectionsJinoiySudJarayoni => 'Судебный процесс и приговор';

  @override
  String get urgentDirectionsJinoiyJabrlanuvchi => 'Права потерпевшего';

  @override
  String get urgentDirectionsJinoiyShaxsgaQarshi =>
      'Побои, телесные повреждения, угрозы';

  @override
  String get urgentDirectionsJinoiyOgirlikFiribgarlik =>
      'Кража, грабёж, мошенничество';

  @override
  String get urgentDirectionsJinoiyIqtisodiyMansab =>
      'Экономические и должностные преступления';

  @override
  String get urgentDirectionsJinoiyGiyohvandlik => 'Наркотические средства';

  @override
  String get urgentDirectionsJinoiyKiberjinoyat =>
      'Киберпреступления и онлайн-обман';

  @override
  String get urgentDirectionsJinoiyVoyagaYetmaganlar =>
      'Дела несовершеннолетних';

  @override
  String get urgentDirectionsJinoiyApellyatsiyaJazo =>
      'Апелляция, освобождение от наказания';

  @override
  String get urgentDirectionsMamuriyQamoqJarima =>
      'Административный арест и штраф';

  @override
  String get urgentDirectionsMamuriyProtokolShikoyat =>
      'Обжалование протокола и постановления';

  @override
  String get urgentDirectionsMamuriyJamoatTartibi =>
      'Нарушение общественного порядка';

  @override
  String get urgentDirectionsMamuriyXodimHarakati =>
      'Жалоба на действия сотрудника ОВД';

  @override
  String get urgentDirectionsMamuriyDavlatOrganiSud =>
      'Обжалование решения госоргана в суде';

  @override
  String get urgentDirectionsMamuriyRuxsatnomaLitsenziya =>
      'Разрешения и лицензии';

  @override
  String get urgentDirectionsMamuriyMigratsiya =>
      'Миграция и иностранцы (депортация)';

  @override
  String get urgentDirectionsMamuriyMajburiyIjro =>
      'Принудительное исполнение и взыскание';

  @override
  String get urgentDirectionsMamuriyQurilishObodonlashtirish =>
      'Правила строительства и благоустройства';

  @override
  String get urgentDirectionsFuqarolikShartnoma =>
      'Нарушение договора и обязательств';

  @override
  String get urgentDirectionsFuqarolikQarz => 'Долг и невозвращённые деньги';

  @override
  String get urgentDirectionsFuqarolikMeros => 'Наследство';

  @override
  String get urgentDirectionsFuqarolikZararTovon => 'Ущерб и компенсация';

  @override
  String get urgentDirectionsFuqarolikIstemolchi => 'Права потребителей';

  @override
  String get urgentDirectionsFuqarolikBankKredit => 'Банк, кредит и микрозайм';

  @override
  String get urgentDirectionsFuqarolikSugurta => 'Страховые споры';

  @override
  String get urgentDirectionsFuqarolikShaanObro => 'Защита чести и достоинства';

  @override
  String get urgentDirectionsFuqarolikVasiylikLayoqat =>
      'Опека и дееспособность';

  @override
  String get urgentDirectionsFuqarolikDavoSud =>
      'Исковое заявление и судебный процесс';

  @override
  String get urgentDirectionsFuqarolikSudQaroriIjro =>
      'Исполнение решения суда';

  @override
  String get urgentDirectionsYtxAvariyaJoyida => 'Что делать на месте ДТП';

  @override
  String get urgentDirectionsYtxAybdorniAniqlash =>
      'Установление виновника и экспертиза';

  @override
  String get urgentDirectionsYtxJabrlanuvchiHalok =>
      'Есть пострадавшие или погибшие';

  @override
  String get urgentDirectionsYtxTovonPuli => 'Взыскание ущерба и компенсации';

  @override
  String get urgentDirectionsYtxSugurtaOsgoKasko => 'Страхование (ОСГО, КАСКО)';

  @override
  String get urgentDirectionsYtxMastHolda => 'Вождение в нетрезвом виде';

  @override
  String get urgentDirectionsYtxGuvohnomaMahrum => 'Лишение водительских прав';

  @override
  String get urgentDirectionsYtxJarimaShikoyat => 'Дорожный штраф и его отмена';

  @override
  String get urgentDirectionsYtxJarimaxona =>
      'Эвакуация автомобиля на штрафстоянку';

  @override
  String get urgentDirectionsOilaAjralish => 'Расторжение брака';

  @override
  String get urgentDirectionsOilaAliment => 'Взыскание алиментов';

  @override
  String get urgentDirectionsOilaBolaYashashJoyi =>
      'Воспитание ребёнка и место жительства';

  @override
  String get urgentDirectionsOilaMulkBolish => 'Раздел имущества супругов';

  @override
  String get urgentDirectionsOilaOtalikOnalik =>
      'Установление отцовства и материнства';

  @override
  String get urgentDirectionsOilaAsrabOlish => 'Усыновление';

  @override
  String get urgentDirectionsOilaVasiylikHomiylik => 'Опека и попечительство';

  @override
  String get urgentDirectionsOilaZorovonlik =>
      'Домашнее насилие, охранный ордер';

  @override
  String get urgentDirectionsOilaOtaOnaHuquqi => 'Лишение родительских прав';

  @override
  String get urgentDirectionsOilaNikohShartnomasi => 'Брачный договор';

  @override
  String get urgentDirectionsOilaXorijiyOila =>
      'Семейные дела с иностранным элементом';

  @override
  String get urgentDirectionsMehnatNoqonuniyBosatish => 'Незаконное увольнение';

  @override
  String get urgentDirectionsMehnatIshHaqi => 'Не выплачивают зарплату';

  @override
  String get urgentDirectionsMehnatMehnatShartnomasi =>
      'Заключение и изменение трудового договора';

  @override
  String get urgentDirectionsMehnatTatilIshVaqti => 'Отпуск и рабочее время';

  @override
  String get urgentDirectionsMehnatIntizomiyJazo => 'Дисциплинарное взыскание';

  @override
  String get urgentDirectionsMehnatQisqartirish => 'Сокращение штата, выплаты';

  @override
  String get urgentDirectionsMehnatMehnatJarohati =>
      'Производственная травма и профзаболевание';

  @override
  String get urgentDirectionsMehnatKamsitishTaqib =>
      'Дискриминация и преследование';

  @override
  String get urgentDirectionsMehnatMehnatNizosiSud =>
      'Комиссия по трудовым спорам и суд';

  @override
  String get urgentDirectionsMehnatXorijdaIsh =>
      'Работа за рубежом и трудовая миграция';

  @override
  String get urgentDirectionsMehnatPensiyaNafaqa => 'Пенсия и пособия';

  @override
  String get urgentDirectionsTadbirkorlikRoyxatdanOtish =>
      'Открытие, изменение и закрытие бизнеса';

  @override
  String get urgentDirectionsTadbirkorlikHamkorNizosi =>
      'Договорной спор с партнёром';

  @override
  String get urgentDirectionsTadbirkorlikQarzUndirish =>
      'Взыскание дебиторской задолженности';

  @override
  String get urgentDirectionsTadbirkorlikTekshiruvBosim =>
      'Проверки и давление на предпринимателя';

  @override
  String get urgentDirectionsTadbirkorlikBankrotlik => 'Банкротство';

  @override
  String get urgentDirectionsTadbirkorlikLitsenziyaRuxsat =>
      'Лицензии и разрешения';

  @override
  String get urgentDirectionsTadbirkorlikDavlatXaridlari =>
      'Госзакупки и тендеры';

  @override
  String get urgentDirectionsTadbirkorlikTaSischilar =>
      'Споры учредителей и долей';

  @override
  String get urgentDirectionsTadbirkorlikIntellektualMulk =>
      'Бренд и интеллектуальная собственность';

  @override
  String get urgentDirectionsTadbirkorlikInvestitsiyaXorijiy =>
      'Инвестиции и иностранные партнёры';

  @override
  String get urgentDirectionsSoliqBojxonaSoliqTekshiruvi =>
      'Налоговая проверка';

  @override
  String get urgentDirectionsSoliqBojxonaSoliqQaroriShikoyat =>
      'Обжалование налогового решения';

  @override
  String get urgentDirectionsSoliqBojxonaSoliqQarziJarima =>
      'Налоговая задолженность и штрафы';

  @override
  String get urgentDirectionsSoliqBojxonaHisobRaqamBloklash =>
      'Блокировка расчётного счёта';

  @override
  String get urgentDirectionsSoliqBojxonaQqsQaytarish => 'Возврат НДС';

  @override
  String get urgentDirectionsSoliqBojxonaJismoniyDeklaratsiya =>
      'Доходы физлица и декларация';

  @override
  String get urgentDirectionsSoliqBojxonaImtiyozRejim =>
      'Налоговые льготы и специальные режимы';

  @override
  String get urgentDirectionsSoliqBojxonaBojxonaRasmiylashtirish =>
      'Таможенное оформление и провоз грузов';

  @override
  String get urgentDirectionsSoliqBojxonaBojxonaTovarMusodara =>
      'Таможенный штраф и изъятие товара';

  @override
  String get urgentDirectionsSoliqBojxonaSoliqJinoyati =>
      'Обвинение в налоговом или таможенном преступлении';

  @override
  String get urgentDirectionsKochmasMulkOldiSotdi => 'Купля-продажа жилья';

  @override
  String get urgentDirectionsKochmasMulkHuquqRoyxat =>
      'Оформление права собственности (кадастр)';

  @override
  String get urgentDirectionsKochmasMulkYerNizosi => 'Спор о земельном участке';

  @override
  String get urgentDirectionsKochmasMulkBuzishKompensatsiya =>
      'Снос жилья и компенсация';

  @override
  String get urgentDirectionsKochmasMulkIjara =>
      'Аренда (квартира, офис, земля)';

  @override
  String get urgentDirectionsKochmasMulkUlushliQurilish =>
      'Долевое строительство и застройщик';

  @override
  String get urgentDirectionsKochmasMulkIpoteka => 'Ипотека и залог';

  @override
  String get urgentDirectionsKochmasMulkUydanChiqarish =>
      'Выселение и переселение';

  @override
  String get urgentDirectionsKochmasMulkOzboshimchaQurilish =>
      'Самовольная постройка и разрешение';

  @override
  String get urgentDirectionsKochmasMulkKopkvartiraliQoshni =>
      'Многоквартирный дом и споры с соседями';

  @override
  String get voiceNoteRecord => 'Записать голосовое';

  @override
  String get voiceNoteLabel => 'Голосовое сообщение';

  @override
  String get voiceNoteRecHint => 'Идёт запись · до 10 минут';

  @override
  String voiceNoteRecLeft(int seconds) {
    return 'Осталось секунд: $seconds';
  }

  @override
  String get voiceNotePaused => 'Пауза · можно продолжить';

  @override
  String get voiceNotePause => 'Пауза';

  @override
  String get voiceNoteResume => 'Продолжить';

  @override
  String get voiceNoteStop => 'Остановить и прослушать';

  @override
  String get voiceNoteReview => 'Прослушайте перед отправкой';

  @override
  String get voiceNoteLimitReached => 'Прошло 10 минут, запись остановлена';

  @override
  String get voiceNoteDiscard => 'Удалить запись';

  @override
  String get voiceNotePlay => 'Прослушать';

  @override
  String get voiceNoteSeek => 'Позиция в голосовом';

  @override
  String get voiceNoteSpeed => 'Скорость воспроизведения';

  @override
  String get voiceNoteMicDeniedTitle => 'Нет доступа к микрофону';

  @override
  String get voiceNoteMicDeniedText =>
      'Чтобы записать голосовое сообщение, разрешите приложению Tezkor Himoya доступ к микрофону в настройках телефона.';

  @override
  String get voiceNoteOpenSettings => 'Открыть настройки';

  @override
  String get voiceNoteInCall => 'Во время звонка голосовое не записать';

  @override
  String get voiceNoteTooShort => 'Голосовое сообщение слишком короткое';

  @override
  String get voiceNoteFailed => 'Не удалось включить микрофон';

  @override
  String get voiceNoteMini => 'Голосовое сообщение';

  @override
  String get voiceTextAction => 'Расшифровать';

  @override
  String get voiceTextLangTitle => 'На каком языке голосовое сообщение?';

  @override
  String get voiceTextLangUz => 'Узбекский';

  @override
  String get voiceTextLangUzLatin => 'Узбекский (латиница)';

  @override
  String get voiceTextLangUzCyrl => 'Узбекский (кириллица)';

  @override
  String get voiceTextLangRu => 'Русский';

  @override
  String get voiceTextLangEn => 'Английский';

  @override
  String get voiceTextLangDownload => 'Загрузится один раз';

  @override
  String get voiceTextLangSetup => 'Нужна настройка телефона';

  @override
  String get voiceTextLoadingAudio => 'Загрузка голосового сообщения…';

  @override
  String voiceTextModel(String lang) {
    return '$lang: загрузка языковой модели';
  }

  @override
  String get voiceTextRunning => 'Расшифровка…';

  @override
  String get voiceTextWaitNote =>
      'Длинное голосовое сообщение может обрабатываться несколько минут.';

  @override
  String voiceTextPercent(int percent) {
    return '$percent%';
  }

  @override
  String get voiceTextQueued => 'В очереди';

  @override
  String get voiceTextOnDevice => 'Расшифровано на телефоне';

  @override
  String get voiceTextAutoNote => 'Автоматический текст, возможны ошибки';

  @override
  String get voiceTextLowConfidence =>
      'Текст получился неточным. Язык выбран верно?';

  @override
  String get voiceTextChangeLang => 'Сменить язык';

  @override
  String get voiceTextHide => 'Скрыть текст';

  @override
  String get voiceTextShow => 'Показать текст';

  @override
  String get voiceTextMore => 'Ещё';

  @override
  String get voiceTextCopy => 'Копировать';

  @override
  String get voiceTextCopied => 'Текст скопирован';

  @override
  String voiceTextA11y(String text) {
    return 'Расшифровано на телефоне: $text';
  }

  @override
  String get voiceTextErrLang => 'Телефон не умеет расшифровывать этот язык.';

  @override
  String voiceTextErrSetup(String lang) {
    return 'На телефоне не установлен язык диктовки ($lang): Настройки → Основные → Клавиатура → Языки диктовки.';
  }

  @override
  String get voiceTextErrDictationOff =>
      'Диктовка выключена: Настройки → Основные → Клавиатура → «Включить диктовку».';

  @override
  String get voiceTextErrModelOffline =>
      'Чтобы один раз загрузить языковую модель, нужен интернет.';

  @override
  String get voiceTextErrFormat =>
      'Не удалось прочитать формат этого голосового сообщения.';

  @override
  String get voiceTextErrEmpty => 'В голосовом сообщении не найдена речь.';

  @override
  String voiceTextErrTooLong(int minutes) {
    return 'Сообщение слишком длинное. Расшифровываем до $minutes минут.';
  }

  @override
  String get voiceTextErrPermission => 'Нет разрешения на распознавание речи.';

  @override
  String get voiceTextOpenSettings => 'Открыть настройки';

  @override
  String get voiceTextErrBusy => 'Телефон занят. Попробуйте чуть позже.';

  @override
  String get voiceTextErrFailed => 'Не удалось расшифровать.';

  @override
  String get voiceTextByServer => 'Расшифровал Tezkor Himoya';

  @override
  String voiceTextA11yServer(String text) {
    return 'Расшифровал Tezkor Himoya: $text';
  }

  @override
  String get voiceTextErrNotParticipant =>
      'Вы не участник этого чата. Поэтому расшифровать нельзя.';

  @override
  String get voiceTextErrRateLimited =>
      'Слишком много запросов. Попробуйте чуть позже.';

  @override
  String get voiceTextErrSttUnavailable =>
      'Расшифровка временно не работает. Попробуйте чуть позже.';

  @override
  String voiceTextRetryIn(String time) {
    return 'Повторить · $time';
  }

  @override
  String get voiceTextErrNotFound =>
      'Голосовое сообщение не найдено. Возможно, оно удалено.';

  @override
  String get voiceTextErrLangRejected =>
      'На этом языке расшифровать нельзя. Выберите другой язык.';

  @override
  String get workspaceTitle => 'Мои файлы';

  @override
  String get workspaceCaseTitle => 'Файлы дела';

  @override
  String get workspaceSearchHints =>
      'Введите имя файла или папки\nИмя файла или папки\nПоиск';

  @override
  String get workspaceSearchClear => 'Очистить поиск';

  @override
  String get workspaceFilterRecent => 'Недавние';

  @override
  String get workspaceFilterStarred => 'Избранное';

  @override
  String get workspacePathLabel => 'Расположение';

  @override
  String workspaceStorage(String used, String total) {
    return 'Хранилище: $used из $total';
  }

  @override
  String workspaceStorageAlmost(String used, String total) {
    return 'Хранилище почти заполнено: $used из $total';
  }

  @override
  String workspaceStorageFull(String used, String total) {
    return 'Хранилище заполнено: $used из $total';
  }

  @override
  String workspaceItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count элемента',
      many: '$count элементов',
      few: '$count элемента',
      one: '$count элемент',
      zero: 'Пусто',
    );
    return '$_temp0';
  }

  @override
  String get workspaceScanPending => 'Проверяется';

  @override
  String get workspaceScanBlocked => 'Опасный файл';

  @override
  String get workspaceScanPendingOpen =>
      'Файл проходит проверку безопасности. Откройте чуть позже.';

  @override
  String get workspaceScanBlockedOpen =>
      'Файл не прошёл проверку безопасности. Открыть его нельзя.';

  @override
  String get workspaceNewFolder => 'Новая папка';

  @override
  String workspaceNewFolderLead(String place) {
    return 'Папка появится в «$place».';
  }

  @override
  String get workspaceUpload => 'Загрузить';

  @override
  String get workspaceUploadTitle => 'Добавить файлы';

  @override
  String get workspaceUploadScan => 'Сканировать документ';

  @override
  String get workspaceUploadScanHint => 'Камерой, сохранится в PDF';

  @override
  String get workspaceUploadGallery => 'Из галереи';

  @override
  String get workspaceUploadGalleryHint => 'Можно выбрать несколько фото';

  @override
  String get workspaceUploadFiles => 'Выбрать файлы';

  @override
  String workspaceUploadFilesHint(int mb) {
    return 'Несколько файлов, каждый до $mb МБ';
  }

  @override
  String workspaceScanName(String date) {
    return 'Скан $date';
  }

  @override
  String workspaceUploading(int done, int total) {
    return 'Загрузка · $done из $total';
  }

  @override
  String get workspaceUploadStop => 'Остановить';

  @override
  String workspaceUploaded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Загружено $count файла',
      many: 'Загружено $count файлов',
      few: 'Загружено $count файла',
      one: 'Загружен $count файл',
    );
    return '$_temp0';
  }

  @override
  String workspaceUploadFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Не загружено $count файла',
      many: 'Не загружено $count файлов',
      few: 'Не загружено $count файла',
      one: 'Не загружен $count файл',
    );
    return '$_temp0';
  }

  @override
  String get workspaceErrQuota =>
      'Достигнут лимит хранилища. Удалите ненужные файлы и попробуйте снова.';

  @override
  String get workspaceErrType => 'Такой тип файла не принимается';

  @override
  String workspaceErrTooBig(int mb) {
    return 'Файл больше $mb МБ';
  }

  @override
  String get workspaceErrEmpty => 'Файл пустой';

  @override
  String get workspaceErrStopped => 'Остановлено';

  @override
  String get workspaceErrPicker => 'Не удалось выбрать файл. Попробуйте снова.';

  @override
  String get workspaceEmptyRoot => 'Файлов пока нет';

  @override
  String get workspaceEmptyRootText =>
      'Храните здесь документы по делам: сканируйте, загружайте из галереи или файлов телефона.';

  @override
  String get workspaceEmptyFolder => 'Папка пуста';

  @override
  String get workspaceEmptyFolderText =>
      'Загрузите файл или создайте в ней новую папку.';

  @override
  String get workspaceRecentEmpty => 'Недавних файлов нет';

  @override
  String get workspaceRecentEmptyText =>
      'Здесь появятся 10 последних загруженных файлов.';

  @override
  String get workspaceStarredEmpty => 'Избранного нет';

  @override
  String get workspaceStarredEmptyText =>
      'Отмечайте важные файлы и папки звёздочкой через «⋮».';

  @override
  String workspaceSearchEmpty(String query) {
    return 'По запросу «$query» ничего не найдено';
  }

  @override
  String get workspaceSearchEmptyText => 'Попробуйте другое слово.';

  @override
  String get workspaceForbiddenTitle => 'Пока недоступно';

  @override
  String get workspaceForbiddenText =>
      'Раздел «Файлы» откроется после подтверждения вашего аккаунта.';

  @override
  String get workspaceActions => 'Действия';

  @override
  String get workspaceMenuShare => 'Поделиться';

  @override
  String get workspaceMenuComments => 'Комментарии';

  @override
  String get workspaceMenuVersions => 'Версии';

  @override
  String get workspaceMenuRename => 'Изменить имя';

  @override
  String get workspaceMenuStar => 'В избранное';

  @override
  String get workspaceMenuUnstar => 'Убрать из избранного';

  @override
  String get workspaceMenuMove => 'Переместить в другую папку';

  @override
  String get workspaceFolderName => 'Название папки';

  @override
  String get workspaceFileName => 'Имя файла';

  @override
  String get workspaceCreate => 'Создать';

  @override
  String get workspaceNameEmpty => 'Введите название';

  @override
  String get workspaceMoveTitle => 'Куда переместить?';

  @override
  String get workspaceMoveTop => 'Верхний уровень';

  @override
  String workspaceMoved(String name) {
    return '«$name» перемещено';
  }

  @override
  String get workspaceSelectMove => 'Переместить';

  @override
  String workspaceMovedMany(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Перемещено $n файлов',
      few: 'Перемещено $n файла',
      one: 'Перемещён $n файл',
    );
    return '$_temp0';
  }

  @override
  String workspaceMovedTo(String name, String folder) {
    return '«$name» перемещён в «$folder»';
  }

  @override
  String get workspaceMoveNewFolderHint => 'Создать и переместить в неё';

  @override
  String workspaceMoveSomeFailed(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Не удалось переместить $n файлов',
      few: 'Не удалось переместить $n файла',
      one: 'Не удалось переместить $n файл',
    );
    return '$_temp0';
  }

  @override
  String get workspaceDropHere => 'Отпустите над папкой';

  @override
  String workspaceDeleteTitle(String name) {
    return 'Удалить «$name»?';
  }

  @override
  String get workspaceDeleteFileLead =>
      'Файл будет удалён навсегда. Это нельзя отменить.';

  @override
  String get workspaceDeleteFolderLead =>
      'Папка удалится вместе со всем содержимым. Это нельзя отменить.';

  @override
  String workspaceDeleteInside(String list) {
    return 'Внутри: $list';
  }

  @override
  String workspaceFoldersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count папки',
      many: '$count папок',
      few: '$count папки',
      one: '$count папка',
    );
    return '$_temp0';
  }

  @override
  String workspaceFilesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count файла',
      many: '$count файлов',
      few: '$count файла',
      one: '$count файл',
    );
    return '$_temp0';
  }

  @override
  String workspaceDeleted(String name) {
    return '«$name» удалено';
  }

  @override
  String get workspaceActionFailed => 'Не удалось выполнить действие';

  @override
  String get workspaceOpenFailed => 'Не удалось открыть файл';

  @override
  String get workspaceShareFailed => 'Не удалось поделиться файлом';

  @override
  String get workspaceOpening => 'Открывается';

  @override
  String get workspaceFileTitle => 'О файле';

  @override
  String workspaceFileAdded(String date) {
    return 'Добавлен: $date';
  }

  @override
  String workspaceCommentsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count комментария',
      many: '$count комментариев',
      few: '$count комментария',
      one: '$count комментарий',
      zero: 'Комментариев пока нет',
    );
    return '$_temp0';
  }

  @override
  String get workspaceCommentsHint => 'Напишите заметку о файле';

  @override
  String get workspaceCommentsEmptyText =>
      'Например: к какому заседанию он нужен или о чём просил клиент.';

  @override
  String get workspaceCommentAdd => 'Добавить';

  @override
  String workspaceVersionsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count версии',
      many: '$count версий',
      few: '$count версии',
      one: '$count версия',
      zero: 'Версий пока нет',
    );
    return '$_temp0';
  }

  @override
  String workspaceVersionNumber(int number) {
    return 'Версия $number';
  }

  @override
  String get workspaceVersionUnnamed => 'Версия';

  @override
  String get workspaceVersionAdd => 'Сохранить версию';

  @override
  String get workspaceVersionAddLead =>
      'Текущее состояние файла запишется в историю версий с вашим комментарием.';

  @override
  String get workspaceVersionNote => 'Комментарий (необязательно)';

  @override
  String get workspaceVersionSaved => 'Версия сохранена';

  @override
  String get workspaceVersionsEmptyText =>
      'Сохраняйте версию перед важными изменениями.';

  @override
  String get workspaceSizeUnits => 'Б|КБ|МБ|ГБ';

  @override
  String get workspaceScansFolder => 'Отсканированные документы';

  @override
  String workspaceScansCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n скана',
      many: '$n сканов',
      few: '$n скана',
      one: '$n скан',
    );
    return '$_temp0';
  }

  @override
  String get workspaceScansEmpty => 'Отсканируйте документ камерой';

  @override
  String get workspaceEmptyShowAll => 'Показать все';

  @override
  String get workspaceClientFolderTag => 'Папка клиента';

  @override
  String get workspaceClientsRootTag => 'Отдельная папка для каждого клиента';

  @override
  String get workspaceChatFiles => 'Файлы из чата';

  @override
  String get workspaceChatFilesFailed => 'Пока не удалось загрузить';

  @override
  String get workspaceChatFilesEmpty => 'В чате пока нет файлов';

  @override
  String workspaceChatVoices(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count голосовых',
      few: '$count голосовых',
      one: '$count голосовое',
    );
    return '$_temp0';
  }

  @override
  String get workspaceChatDocs => 'Документы';

  @override
  String get workspaceChatImages => 'Фото';

  @override
  String get workspaceChatVoicesTab => 'Голосовые';

  @override
  String get workspaceChatFilesNone => 'Файлов такого типа нет';

  @override
  String get workspaceChatFromClient => 'Отправил клиент';

  @override
  String get workspaceChatFromMe => 'Отправили вы';

  @override
  String get workspaceChatVoiceNote => 'Голосовое сообщение';

  @override
  String get workspaceChatOpenChat => 'Открыть чат';

  @override
  String get workspaceChatTranscribing => 'Расшифровываем…';

  @override
  String get workspaceChatTranscribe => 'В текст';

  @override
  String get workspaceSttConvert => 'Перевести в текст';

  @override
  String workspaceSttSelected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Выбрано $count',
      many: 'Выбрано $count',
      few: 'Выбрано $count',
      one: 'Выбран $count',
    );
    return '$_temp0';
  }

  @override
  String get workspaceSttSelectAll => 'Выбрать все';

  @override
  String get workspaceSttSelectCancel => 'Отменить выбор';

  @override
  String workspaceSttSelectLimit(int max) {
    return 'За раз можно выбрать до $max файлов.';
  }

  @override
  String get workspaceSttQueued => 'В очереди';

  @override
  String get workspaceSttProcessing => 'Преобразуется';

  @override
  String get workspaceSttReady => 'Текст готов';

  @override
  String get workspaceSttFailed => 'Ошибка';

  @override
  String get workspaceSttNotAudio => 'Не аудио';

  @override
  String get workspaceSttHint =>
      'Длинные записи могут обрабатываться несколько минут. Приложение можно закрыть. Когда текст будет готов, мы сообщим.';

  @override
  String get workspaceSttLangTitle => 'На каком языке запись?';

  @override
  String get workspaceSttLangAuto => 'Автоматически';

  @override
  String get workspaceSttLangUz => 'O\'zbekcha';

  @override
  String get workspaceSttLangRu => 'Русский';

  @override
  String get workspaceSttLangRuHint =>
      'Если запись на русском, выберите «Русский».';

  @override
  String workspaceSttSheetLead(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count записи будут преобразованы в текст.',
      many: '$count записей будут преобразованы в текст.',
      few: '$count записи будут преобразованы в текст.',
      one: '$count запись будет преобразована в текст.',
    );
    return '$_temp0';
  }

  @override
  String workspaceSttSent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count записи поставлены в очередь',
      many: '$count записей поставлено в очередь',
      few: '$count записи поставлены в очередь',
      one: '$count запись поставлена в очередь',
    );
    return '$_temp0';
  }

  @override
  String get workspaceSttAlreadyReady => 'Текст уже готов';

  @override
  String workspaceSttSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count файла не аудио. Они не будут преобразованы.',
      many: '$count файлов не аудио. Они не будут преобразованы.',
      few: '$count файла не аудио. Они не будут преобразованы.',
      one: '$count файл не аудио. Он не будет преобразован.',
    );
    return '$_temp0';
  }

  @override
  String get workspaceSttRateTitle => 'Немного подождите';

  @override
  String get workspaceSttRateText => 'За час можно преобразовать до 60 файлов.';

  @override
  String workspaceSttRateWait(String time) {
    return 'Повторите через $time.';
  }

  @override
  String get workspaceSttForbidden =>
      'Преобразование в текст доступно только подтверждённым адвокатам и юристам.';

  @override
  String get workspaceSttFileForbidden => 'У вас нет доступа к этому файлу.';

  @override
  String get workspaceSttFileNotFound => 'Файл не найден. Возможно, он удалён.';

  @override
  String get workspaceSttErrUnreadable =>
      'Файл повреждён или его формат не поддерживается.';

  @override
  String get workspaceSttErrTooLong =>
      'Запись слишком длинная. Максимум 4 часа.';

  @override
  String get workspaceSttErrMissing => 'Файл больше недоступен.';

  @override
  String get workspaceSttErrStale =>
      'Преобразование заняло слишком много времени. Попробуйте ещё раз.';

  @override
  String get workspaceSttErrBusy => 'Сервис сейчас занят. Попробуйте позже.';

  @override
  String get workspaceSttErrFailed =>
      'Не удалось преобразовать в текст. Попробуйте ещё раз.';

  @override
  String get workspaceSttMenuView => 'Открыть текст';

  @override
  String get workspaceSttTitle => 'Текст записи';

  @override
  String get workspaceSttMachine =>
      'Текст подготовлен автоматически. В нём могут быть ошибки.';

  @override
  String get workspaceSttCopied => 'Текст скопирован';

  @override
  String get workspaceSttShareFailed => 'Не удалось поделиться текстом';

  @override
  String get workspaceSttTabText => 'Текст';

  @override
  String get workspaceSttTabTimes => 'По времени';

  @override
  String get workspaceSttNoSpeech => 'Речь не найдена';

  @override
  String get workspaceSttNoSpeechText => 'В записи нет распознаваемой речи.';

  @override
  String get workspaceSttNotRequested => 'Ещё не преобразовано в текст';

  @override
  String get workspaceSttNotRequestedText =>
      'Преобразуйте запись, и текст появится здесь.';

  @override
  String get workspaceSttQueuedTitle => 'Ожидает в очереди';

  @override
  String get workspaceSttProcessingTitle => 'Преобразуется в текст';

  @override
  String get workspaceSttFailedTitle => 'Не удалось преобразовать';

  @override
  String get workspaceSttLangNameUz => 'Узбекский';

  @override
  String get workspaceSttLangNameRu => 'Русский';

  @override
  String get workspaceSttExportTitle => 'Автоматически подготовленный текст';

  @override
  String workspaceSttExportName(String name) {
    return 'Текст $name';
  }

  @override
  String workspaceSttSeek(String time) {
    return 'Слушать с $time';
  }

  @override
  String get workspaceSttCaf =>
      'Запись CAF не принимается. Сохраните её в M4A или WAV.';

  @override
  String get workspaceSttOfferTitle => 'Записи загружены';

  @override
  String workspaceSttOfferText(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count записи можно преобразовать в текст.',
      many: '$count записей можно преобразовать в текст.',
      few: '$count записи можно преобразовать в текст.',
      one: '$count запись можно преобразовать в текст.',
    );
    return '$_temp0';
  }
}
