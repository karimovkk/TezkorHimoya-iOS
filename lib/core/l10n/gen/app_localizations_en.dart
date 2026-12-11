// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get accountClosureSheetTitle => 'Delete your account?';

  @override
  String accountClosureSheetLead(int days) {
    return 'Your account data will be fully deleted within $days days. During this time you can cancel the deletion and restore your account.';
  }

  @override
  String get accountClosureRemoved =>
      'Your name, phone number, chat messages and files are deleted.';

  @override
  String get accountClosureKept =>
      'Payment and order records are kept as the law requires.';

  @override
  String get accountClosureActive =>
      'Active orders, subscriptions and payments must be finished first.';

  @override
  String get accountClosureSignOutNote =>
      'You\'ll be signed out after the request. To cancel, sign in again.';

  @override
  String get accountClosureAfterDeadline =>
      'After the deadline you can no longer sign in or restore the account.';

  @override
  String get accountClosureSendCode => 'Get a confirmation code';

  @override
  String accountClosureCodeSent(String method) {
    return 'We sent the code via $method. Enter it to confirm the deletion.';
  }

  @override
  String get accountClosureCodeSentPlain =>
      'We sent the code. Enter it to confirm the deletion.';

  @override
  String get accountClosureMethodBot => 'the Tezkor Himoya Telegram bot';

  @override
  String get accountClosureMethodSms => 'SMS';

  @override
  String get accountClosureMethodGateway => 'Telegram Verification Codes';

  @override
  String get accountClosureCodeBlocked =>
      'The code expired or was entered wrong too many times. Get a new code.';

  @override
  String get accountClosureCodeStale =>
      'This confirmation is no longer valid. Get a new code.';

  @override
  String get accountClosureCancelExpired =>
      'The cancellation period has ended. The account is being deleted.';

  @override
  String get accountClosureConsent =>
      'I\'ve read this and agree to delete my account';

  @override
  String get accountClosureConsentNeeded => 'Tick the box to continue';

  @override
  String get accountClosureConfirm => 'Delete account';

  @override
  String get accountClosureStepTerms => 'Terms';

  @override
  String get accountClosureStepCode => 'Confirmation';

  @override
  String get accountClosureBlockedTitle => 'Finish these first';

  @override
  String get accountClosureBlockedLead =>
      'After that you can delete your account.';

  @override
  String get accountClosureKindActiveOrder => 'Active order';

  @override
  String get accountClosureKindActiveCase => 'Active case';

  @override
  String get accountClosureKindActiveDocumentRequest => 'Document request';

  @override
  String get accountClosureKindActiveCall => 'Ongoing call';

  @override
  String get accountClosureKindActiveSubscription => 'Active subscription';

  @override
  String get accountClosureKindOpenPayment => 'Unfinished payment';

  @override
  String get accountClosureKindFinancialObligation => 'Unsettled payments';

  @override
  String get accountClosureKindOther => 'Unfinished item';

  @override
  String accountClosureSubEnds(String date) {
    return 'Active until $date';
  }

  @override
  String get accountClosureAutoRenewOn => 'Renews automatically';

  @override
  String get accountClosureAutoRenewOff => 'Auto-renewal is off';

  @override
  String get accountClosureAutoRenewAction => 'Turn off auto-renewal';

  @override
  String get accountClosureAutoRenewTitle => 'Turn off auto-renewal?';

  @override
  String get accountClosureAutoRenewLead =>
      'Your subscription works until the end of the current period. The payment isn\'t refunded. Once it ends, you can delete your account.';

  @override
  String get accountClosureAutoRenewDone => 'Auto-renewal turned off';

  @override
  String get accountClosureDoneTitle =>
      'Your account is scheduled for deletion';

  @override
  String accountClosureDoneText(String date) {
    return 'Your data will be fully deleted on $date. Until then you can sign in and cancel the deletion.';
  }

  @override
  String get accountClosureDoneTextPlain =>
      'Until the scheduled date you can sign in and cancel the deletion.';

  @override
  String get accountClosureDoneButton => 'Got it';

  @override
  String get accountClosureStatusTitle => 'Your account is being deleted';

  @override
  String accountClosureStatusText(String date) {
    return 'Your data will be fully deleted on $date. Until then you can cancel the deletion and restore your account.';
  }

  @override
  String get accountClosureStatusTextPlain =>
      'You can cancel the deletion and restore your account.';

  @override
  String get accountClosureHoldTitle => 'Deletion is on hold';

  @override
  String get accountClosureHoldText =>
      'The final check found unfinished items. Finish them or cancel the deletion.';

  @override
  String get accountClosureCancel => 'Cancel deletion';

  @override
  String get accountClosureCancelProcess => 'Cancelling the deletion.';

  @override
  String get accountClosureCancelDoneTitle => 'Your account is restored';

  @override
  String get accountClosureCancelDoneText => 'Sign in again to continue.';

  @override
  String get accountClosureCancelledNotice =>
      'The deletion was cancelled. Sign in again.';

  @override
  String get accountClosureCannotCancel =>
      'The deletion can no longer be cancelled.';

  @override
  String get accountClosureCompletedTitle => 'The account was deleted';

  @override
  String get accountClosureCompletedText =>
      'This account can no longer be used to sign in.';

  @override
  String get accountClosureMissingTitle => 'Request not found';

  @override
  String get accountClosureMissingText => 'Sign in again.';

  @override
  String get accountClosureSignOut => 'Sign out';

  @override
  String get activityJournalTitle => 'Activity log';

  @override
  String get activityJournalLead =>
      'Every action on your account: who, when, from which device and what changed.';

  @override
  String get activityJournalExport => 'Download Excel';

  @override
  String get activityJournalEmpty => 'No entries yet';

  @override
  String get activityJournalMore => 'Show more';

  @override
  String get activityHistoryTitle => 'History';

  @override
  String get activityHistoryOpen => 'History';

  @override
  String get activityHistoryAll => 'Full history';

  @override
  String get agentTitle => 'AI assistant';

  @override
  String get agentHubLead =>
      'Keeps track of your work and reminds you of what matters. Anything the client will see, and other important steps, happens only with your approval.';

  @override
  String get agentVoiceStart => 'Talk by voice';

  @override
  String get agentApprovals => 'Needs your approval';

  @override
  String get agentApprovalsNone => 'Nothing to approve right now';

  @override
  String get agentStatus => 'Overview';

  @override
  String get agentAwaitingPay => 'Waiting for client payment';

  @override
  String agentAwaitingPayValue(int count, String amount) {
    return '$count · $amount';
  }

  @override
  String get agentRatingNow => 'Your rating';

  @override
  String get agentReminders => 'Reminders';

  @override
  String get agentAdvice => 'Raise your rating';

  @override
  String get agentAdviceRisks => 'May lower your rating';

  @override
  String agentAdviceGain(String delta) {
    return '+$delta points';
  }

  @override
  String get agentCalls => 'Assistant calls';

  @override
  String get agentCallsEmpty => 'The assistant hasn\'t called yet';

  @override
  String get agentSettings => 'Settings';

  @override
  String get agentCallsEnabled => 'Let the assistant call me';

  @override
  String get agentCallsEnabledNote =>
      'Calls through the app when there is a new order, an approval or a reminder';

  @override
  String get agentQuiet => 'Quiet hours';

  @override
  String get agentQuietNote =>
      'The assistant doesn\'t call during this time, and the briefing waits until it ends';

  @override
  String get agentQuietStart => 'Starts';

  @override
  String get agentQuietEnd => 'Ends';

  @override
  String agentTimeRange(String start, String end) {
    return '$start – $end';
  }

  @override
  String get agentBriefing => 'Morning briefing';

  @override
  String get agentBriefingNote =>
      'A short daily summary of new orders, deadlines, approvals, tasks and reminders';

  @override
  String get agentBriefingTime => 'Briefing time';

  @override
  String get agentBriefingVoice => 'Read the briefing aloud';

  @override
  String get agentLang => 'Assistant language';

  @override
  String get agentLangUz => 'Uzbek';

  @override
  String get agentLangRu => 'Russian';

  @override
  String get agentTraining => 'Help improve the AI';

  @override
  String get agentTrainingNote => 'Optional. You can turn it off at any time.';

  @override
  String get agentTrainingText =>
      'From the day you turn this on, your work sessions with the AI assistant are used to improve its quality. Names, phone numbers, addresses and document numbers are hidden automatically, but don\'t rely on that alone for confidential content. The data is prepared only by Tezkor Himoya staff and isn\'t shared with other clients. If you turn it off, new data is no longer included.';

  @override
  String agentTrainingSince(String date) {
    return 'On since $date';
  }

  @override
  String get agentSaved => 'Saved';

  @override
  String get agentApprovalTitle => 'Approve action';

  @override
  String get agentApprovalRiskExternal => 'The client will see this action';

  @override
  String get agentApprovalRiskDraft => 'This action only changes your own data';

  @override
  String get agentApprovalContent => 'Text';

  @override
  String get agentApprovalDetails => 'Details';

  @override
  String agentApprovalUntil(String time) {
    return 'Can be approved until $time';
  }

  @override
  String get agentApprovalExpired => 'The approval time has run out';

  @override
  String get agentApprove => 'Approve';

  @override
  String get agentReject => 'Reject';

  @override
  String get agentRejectTitle => 'Reject this action?';

  @override
  String get agentRejectText => 'The assistant won\'t carry it out.';

  @override
  String get agentApprovalExecuted => 'Done';

  @override
  String get agentApprovalRejected => 'Rejected';

  @override
  String get agentApprovalFailed =>
      'Approved, but not carried out. Ask the assistant again.';

  @override
  String get agentApprovalChanged =>
      'The details changed. Please review the updated version.';

  @override
  String get agentApprovalDecided => 'This action has already been decided';

  @override
  String get agentActionSaveDraft => 'Save a draft';

  @override
  String get agentActionConfirmDraft => 'Confirm a document draft';

  @override
  String get agentActionClientMessage => 'Send a message to the client';

  @override
  String get agentActionTask => 'Create a task';

  @override
  String get agentActionTaskStatus => 'Change a task status';

  @override
  String get agentActionReminder => 'Set a reminder';

  @override
  String get agentActionOther => 'Assistant action';

  @override
  String get agentVoiceTitle => 'Voice assistant';

  @override
  String get agentVoiceConnecting => 'Connecting';

  @override
  String get agentVoiceReconnecting => 'Reconnecting';

  @override
  String get agentVoiceListening => 'Listening';

  @override
  String get agentVoiceThinking => 'Thinking';

  @override
  String get agentVoiceSpeaking => 'Speaking';

  @override
  String get agentVoiceAwaiting => 'Waiting for your answer';

  @override
  String get agentVoiceHint =>
      'Ask your question. For example: \"What do I have today?\"';

  @override
  String get agentVoiceEnd => 'End';

  @override
  String get agentVoiceMute => 'Mute';

  @override
  String get agentVoiceUnmute => 'Unmute';

  @override
  String get agentVoiceInterrupt => 'Stop';

  @override
  String get agentVoiceBriefing => 'Hear the briefing';

  @override
  String get agentVoiceMicDenied => 'Allow microphone access to talk';

  @override
  String get agentVoiceOpenSettings => 'Open settings';

  @override
  String get agentVoiceOpenApproval => 'Approve in the app';

  @override
  String get agentVoiceAppConfirm =>
      'This is an important action. Approve it in the app.';

  @override
  String get agentVoiceOrderConfirm => 'Accept the order in the app';

  @override
  String get agentVoiceOpenOrder => 'Open the order';

  @override
  String get agentVoiceClosed => 'Conversation ended';

  @override
  String get agentVoiceRestart => 'Start again';

  @override
  String get agentVoiceBusy =>
      'The assistant is busy. Try again a little later.';

  @override
  String get agentVoiceAlready =>
      'Another voice conversation is still open. Close it and start again.';

  @override
  String get agentVoiceCallGone => 'This call is no longer active';

  @override
  String get agentVoiceSummary => 'Call summary';

  @override
  String get agentVoiceYou => 'You';

  @override
  String get agentRingTitle => 'AI assistant is calling';

  @override
  String get agentRingOrder => 'New order';

  @override
  String get agentRingApproval => 'Approval request';

  @override
  String get agentRingReminder => 'Reminder';

  @override
  String get agentRingBriefing => 'Morning briefing';

  @override
  String get agentRingAnswer => 'Answer';

  @override
  String get agentRingDecline => 'Decline';

  @override
  String get agentCallRinging => 'Ringing';

  @override
  String get agentCallAnswered => 'Answered';

  @override
  String get agentCallCompleted => 'Completed';

  @override
  String get agentCallMissed => 'Missed';

  @override
  String get agentCallDeclined => 'Declined';

  @override
  String get agentCallCancelled => 'Cancelled';

  @override
  String get agentUpdateAction => 'Status update';

  @override
  String get agentUpdateTitle => 'Status update for the client';

  @override
  String get agentUpdateLead =>
      'The message is built from the order details. Review it, edit if needed and send.';

  @override
  String get agentUpdateTone => 'Tone';

  @override
  String get agentToneNeutral => 'Neutral';

  @override
  String get agentToneWarm => 'Warm';

  @override
  String get agentToneFormal => 'Formal';

  @override
  String get agentToneBrief => 'Brief';

  @override
  String get agentUpdateLanguage => 'Message language';

  @override
  String get agentUpdateNextStep => 'Include the next step';

  @override
  String get agentUpdatePrepare => 'Prepare the message';

  @override
  String get agentUpdateText => 'Message text';

  @override
  String get agentUpdateSend => 'Send to chat';

  @override
  String get agentUpdateSent => 'Message sent to the chat';

  @override
  String get agentUpdateStale =>
      'The order status changed. Prepare the message again.';

  @override
  String get agentUpdateNotSent =>
      'The message wasn\'t sent. Try sending it again.';

  @override
  String get agentUpdateStillSending =>
      'The message is still being sent. Check the chat in a moment.';

  @override
  String get agentUpdateNoChat => 'The chat with the client isn\'t open yet';

  @override
  String agentUpdateUntil(String time) {
    return 'Draft kept until $time';
  }

  @override
  String get agentUpdateTooShort => 'Write at least 10 characters';

  @override
  String agentEntryPending(int count) {
    return 'Waiting for your approval: $count';
  }

  @override
  String get agentEntryVoice => 'Voice chat';

  @override
  String get agentEntryApprovals => 'approvals';

  @override
  String get agentEntrySettings => 'settings';

  @override
  String agentEntryJoin(String first, String last) {
    return '$first and $last';
  }

  @override
  String get agentCopilotTitle => 'AI assistant for the lawyer';

  @override
  String get agentCopilotLead =>
      'The lawyer wants AI assistant hints during this conversation. No audio is recorded. Only the lawyer sees the conversation text. If the lawyer confirms, a summary is saved to the case files and may quote you. If you don\'t agree, the assistant won\'t run.';

  @override
  String get agentCopilotYes => 'I agree';

  @override
  String get agentCopilotNo => 'I don\'t agree';

  @override
  String get agentCopilotFailed =>
      'Your answer didn\'t go through. Please try again.';

  @override
  String get agentVoiceInterrupted =>
      'The conversation was interrupted. Start again to continue.';

  @override
  String get agentVoiceInCall =>
      'A call is in progress. Start again when it ends.';

  @override
  String get agentVoiceLost =>
      'The connection was lost. Check your internet and start again.';

  @override
  String get agentVoiceMicFailed => 'The microphone didn\'t work. Try again.';

  @override
  String get agentVoiceFailed => 'Couldn\'t connect. Try again a little later.';

  @override
  String get agentVoiceOff =>
      'The assistant is temporarily unavailable. Try again a little later.';

  @override
  String get agentVoiceLimit =>
      'You\'ve reached today\'s request limit. Try again tomorrow.';

  @override
  String get agentVoiceMissed => 'I didn\'t catch that. Please say it again.';

  @override
  String get agentVoiceBriefingLead =>
      'A short summary of today\'s work, deadlines and approvals';

  @override
  String agentVoiceMorePending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count more actions are waiting for your approval',
      one: '$count more action is waiting for your approval',
    );
    return '$_temp0';
  }

  @override
  String get agentVoiceOpenApprovals => 'Open approvals';

  @override
  String get agentApprovalKind => 'Type';

  @override
  String get agentApprovalLinked => 'Related to';

  @override
  String get agentApprovalNote => 'Note';

  @override
  String get agentApprovalEntityOrder => 'Order';

  @override
  String get agentApprovalEntityCase => 'Case';

  @override
  String get agentApprovalMessage => 'Message to the client';

  @override
  String get agentApprovalMessageUnreadable =>
      'Couldn\'t load the message text, so it can\'t be approved. Try again or reject it.';

  @override
  String get agentApprovalMessageChanged =>
      'The message text has changed. Prepare a new status message.';

  @override
  String get agentApprovalMessageSent => 'This message has already been sent';

  @override
  String get agentApprovalFailedStale =>
      'The message is out of date: the order status changed.';

  @override
  String get agentApprovalFailedContact =>
      'The message contains a phone number or a link, so it can\'t be sent.';

  @override
  String get agentArtifactDraft => 'Draft';

  @override
  String get agentArtifactNote => 'Note';

  @override
  String get agentArtifactPlan => 'Work plan';

  @override
  String get agentArtifactTimeline => 'Timeline';

  @override
  String get agentArtifactEvidence => 'Evidence map';

  @override
  String get agentArtifactMeeting => 'Meeting summary';

  @override
  String get agentArtifactReply => 'Draft reply to the client';

  @override
  String get agentArtifactComplaint => 'Draft complaint';

  @override
  String get agentArtifactDocument => 'Draft document';

  @override
  String get agentArtifactHandoff => 'Handoff note';

  @override
  String get agentBriefingVoiceNote =>
      'The briefing comes as an assistant call';

  @override
  String agentBriefingDelayed(String time) {
    return 'Because of quiet hours, the briefing comes at $time';
  }

  @override
  String get agentBriefingNever =>
      'This time falls in quiet hours, so the briefing won\'t come. Choose another time.';

  @override
  String get agentBriefingToday => 'Today\'s briefing';

  @override
  String get agentBriefingListen => 'Listen';

  @override
  String agentTrainingOff(String date) {
    return 'Turned off on $date';
  }

  @override
  String get agentChatHints =>
      'Ask about tasks, orders or deadlines\nAsk about tasks or deadlines\nAsk the assistant';

  @override
  String get agentChatReplyHints => 'Type your answer\nYour answer';

  @override
  String get agentChatGreeting => 'Where shall we start?';

  @override
  String get agentChatLead =>
      'Ask about today\'s work, the status of your orders and procedural deadlines.';

  @override
  String get agentChatPromptToday => 'What do I have to do today?';

  @override
  String get agentChatPromptOrders => 'What is the status of my active orders?';

  @override
  String get agentChatPromptAppeal =>
      'When does the appeal deadline expire if the decision was issued on 2 December?';

  @override
  String get agentChatThinking => 'Preparing an answer…';

  @override
  String get agentChatElapsed => 'Elapsed';

  @override
  String get agentChatStop => 'Stop';

  @override
  String get agentChatStopped => 'Stopped.';

  @override
  String get agentChatTimeout => 'No answer came. Please try again.';

  @override
  String get agentChatRate =>
      'Questions were sent too quickly. Please try again shortly.';

  @override
  String get agentChatFailed =>
      'The assistant could not complete the request. Please try again.';

  @override
  String get agentChatRunLimit =>
      'The assistant could not finish the answer. Try a shorter question.';

  @override
  String get agentChatApproval =>
      'This action is waiting for your approval. The assistant continues once you approve.';

  @override
  String get agentChatApprovalOpen => 'View the approval';

  @override
  String get agentChatQuestion => 'The assistant needs a detail from you.';

  @override
  String get agentChatAnswerBelow => 'Type your answer below.';

  @override
  String get agentChatClientWait =>
      'The assistant is waiting for the client\'s reply.';

  @override
  String get agentChatPending => 'The answer is still being prepared.';

  @override
  String get agentChatCheck => 'Check';

  @override
  String get agentChatOpenItems => 'Open items';

  @override
  String get agentChatNew => 'New chat';

  @override
  String get agentEntryTalk => 'text and voice chat';

  @override
  String get agentEntryChat => 'Text chat';

  @override
  String get agentWindowOpen => 'Open the AI assistant';

  @override
  String get agentWindowClose => 'Minimize';

  @override
  String get agentWindowReady => 'Ready';

  @override
  String get agentWindowActing => 'Opening the screen…';

  @override
  String get agentWindowGreeting => 'What should I open?';

  @override
  String get agentWindowLead =>
      'Say or type an order, client, file or task. I will open it and point to the right place.';

  @override
  String get agentWindowHints =>
      'Say or type what to open\nWhat should I open?\nAsk';

  @override
  String get agentWindowPromptOrders => 'Show today\'s orders';

  @override
  String get agentWindowPromptPlan => 'Show my plan for today';

  @override
  String get agentWindowPromptTask => 'Help me add a new task';

  @override
  String get agentWindowKeyboard => 'Type instead';

  @override
  String get agentWindowVoiceLead => 'Speak and I will open it';

  @override
  String get agentWindowVoiceHint => 'For example: “Show today\'s orders”';

  @override
  String get agentCardOpen => 'Open';

  @override
  String get agentCardOrderNew => 'New';

  @override
  String get agentCardOrderActive => 'In progress';

  @override
  String get agentCardOrderDone => 'Completed';

  @override
  String get agentCardOrderCancelled => 'Cancelled';

  @override
  String get agentCardPaid => 'Paid';

  @override
  String get agentCardUnpaid => 'Unpaid';

  @override
  String get agentCardPayPending => 'Payment pending';

  @override
  String agentCardActiveOrders(int count) {
    return '$count active orders';
  }

  @override
  String get agentCardNoActive => 'No active orders';

  @override
  String agentCardDue(String date) {
    return 'Due: $date';
  }

  @override
  String get agentCardPriorityLow => 'Low';

  @override
  String get agentCardPriorityNormal => 'Medium';

  @override
  String get agentCardPriorityHigh => 'High';

  @override
  String get agentCardPriorityUrgent => 'Urgent';

  @override
  String get agentCardTaskDone => 'Done';

  @override
  String get agentResultsTitle => 'Found';

  @override
  String agentResultsShown(int shown, int total) {
    return '$shown of $total';
  }

  @override
  String get agentResultsTasks => 'Tasks';

  @override
  String get agentResultsEvents => 'Calendar';

  @override
  String get agentResultsOrders => 'Orders';

  @override
  String get agentResultsFiles => 'Files';

  @override
  String get agentResultsClients => 'Clients';

  @override
  String get agentUiNotFound => 'Not found on the screen';

  @override
  String get agentUiNoteScreen =>
      'Couldn\'t open this screen. The result is here.';

  @override
  String get agentUiNoteTarget =>
      'Not found on the screen. The result is here.';

  @override
  String get agentUiNoteForm => 'Couldn\'t open the form.';

  @override
  String get agentPrefillBanner => 'Prepared by the agent — check and save';

  @override
  String get agentPrefillSend => 'The agent drafted a message — check and send';

  @override
  String get agentPrefillPickChat =>
      'The agent drafted a message. Pick a chat and the text will go into the input field.';

  @override
  String get agentTourNext => 'Next';

  @override
  String get agentTourBack => 'Back';

  @override
  String get agentTourDone => 'Got it';

  @override
  String get agentTourClose => 'Close';

  @override
  String agentTourStep(int index, int total) {
    return '$index / $total';
  }

  @override
  String get agentPeekOpen => 'Open the reply';

  @override
  String get agentFilterToday => 'Today';

  @override
  String get agentFilterYesterday => 'Yesterday';

  @override
  String get agentFilterTomorrow => 'Tomorrow';

  @override
  String get agentFilterThisWeek => 'This week';

  @override
  String get agentFilterLastWeek => 'Last week';

  @override
  String get agentFilterNextWeek => 'Next week';

  @override
  String get agentFilterThisMonth => 'This month';

  @override
  String get agentFilterLastMonth => 'Last month';

  @override
  String get agentFilterMonthToDate => 'Month to date';

  @override
  String agentFilterRange(String from, String to) {
    return '$from – $to';
  }

  @override
  String get agentFilterRemove => 'Remove filter';

  @override
  String get agentFileTypePdf => 'PDF';

  @override
  String get agentFileTypeDoc => 'Text documents';

  @override
  String get agentFileTypeSheet => 'Spreadsheets';

  @override
  String get agentFileTypeImage => 'Images';

  @override
  String get agentFileTypeAudio => 'Audio';

  @override
  String get agentFileTypeVideo => 'Video';

  @override
  String get agentFileTypeArchive => 'Archives';

  @override
  String get agentFileTypeOther => 'Other files';

  @override
  String get agentFilterClient => 'Client';

  @override
  String agentDocPage(int page) {
    return 'Shown by the AI assistant: page $page';
  }

  @override
  String get agentFilterEmpty => 'Nothing matches the filter';

  @override
  String get agentFilterEmptyText => 'Remove the filter to see everything.';

  @override
  String get agentFilterShowAll => 'Show all';

  @override
  String agentFilterDue(String range) {
    return 'Due: $range';
  }

  @override
  String get agentTalkGreeting => 'How can I help?';

  @override
  String get agentTalkLead => 'For example: “Open today\'s orders”';

  @override
  String get agentTalkHint => 'Hold to talk';

  @override
  String get agentTalkListening => 'Speak…';

  @override
  String get agentTalkRelease => 'Release and I\'ll do it';

  @override
  String get agentTalkFinishing => 'Understanding…';

  @override
  String get agentTalkBusy => 'Working on it…';

  @override
  String get agentTalkNotHeard =>
      'I didn\'t catch that. Hold and say it again.';

  @override
  String get agentTalkHold => 'Keep holding the button while you speak.';

  @override
  String get agentTalkButton => 'Hold to talk';

  @override
  String get aiTitle => 'Artificial intelligence';

  @override
  String get aiNewChat => 'New chat';

  @override
  String get aiChatsTitle => 'Chats';

  @override
  String get aiNoChats => 'No chats yet';

  @override
  String get aiNoChatsHint =>
      'Write your legal question. TH AI answers with references to the law.';

  @override
  String get aiGroupToday => 'Today';

  @override
  String get aiGroupYesterday => 'Yesterday';

  @override
  String get aiGroupWeek => 'This week';

  @override
  String get aiGroupOlder => 'Earlier';

  @override
  String get aiPlans => 'Plans';

  @override
  String get aiEmptyTitle => 'How can I help?';

  @override
  String get aiEmptyText =>
      'Ask about your situation, a document or a case. TH AI answers with references to the law.';

  @override
  String aiHi(String name) {
    return 'Hello, $name';
  }

  @override
  String get aiCapCites => 'Answers cite the law';

  @override
  String get aiCapPrivate => 'Personal data is masked';

  @override
  String get aiCapAlways => 'Answers 24/7';

  @override
  String get aiSuggestion1 =>
      'I\'ve been called in for questioning. What are my rights?';

  @override
  String get aiSuggestion2 => 'How do I draft a lease agreement?';

  @override
  String get aiSuggestion3 => 'My wages haven\'t been paid for 3 months.';

  @override
  String get aiSuggestion4 => 'I want to open an LLC and protect my trademark.';

  @override
  String get aiInputHint => 'Message TH AI…';

  @override
  String get aiSend => 'Send';

  @override
  String get aiDisclaimer =>
      'TH AI can make mistakes. The final legal decision stays with a lawyer.';

  @override
  String get aiPrivacyNote =>
      'Personal data (phone, email, PINFL, passport) is masked before it is sent.';

  @override
  String get aiGuestDailyLimit =>
      'You\'ve used your free questions. Sign up or log in to keep going.';

  @override
  String get aiGuestTotalLimit =>
      'You\'ve used all the free guest questions. Sign up to keep going.';

  @override
  String get aiLimitReached =>
      'You have used the free limit for guest questions. Verify your phone number to continue.';

  @override
  String get aiGuestGateTitle => 'Your free limit is used up';

  @override
  String get aiGuestGateText => 'Register to get 5 more free questions.';

  @override
  String get aiGuestRegister => 'Sign up';

  @override
  String get aiGuestLogin => 'Log in';

  @override
  String aiGuestRemaining(int count) {
    return 'Free questions left without signing up: $count';
  }

  @override
  String get aiQuotaTitle => 'Monthly limit reached';

  @override
  String aiQuotaReached(int used, int limit) {
    return 'Your monthly AI limit is used up ($used / $limit). Upgrade your plan to continue.';
  }

  @override
  String get aiQuotaReachedShort =>
      'Your monthly AI limit is used up. Upgrade your plan to continue.';

  @override
  String get aiUpgradePlan => 'Upgrade plan';

  @override
  String get aiSources => 'Sources';

  @override
  String get aiCheckedDocs => 'Documents checked';

  @override
  String aiMoreSources(int count) {
    return '$count more';
  }

  @override
  String get aiShowMore => 'Show full quote';

  @override
  String get aiShowLess => 'Show less';

  @override
  String get aiOpenSource => 'Open article';

  @override
  String get aiCreateDocRequest => 'Create a document request';

  @override
  String get aiThinkingSub => 'Based on the laws of Uzbekistan';

  @override
  String get aiElapsed => 'Elapsed';

  @override
  String get aiSlow =>
      'The answer is on its way. A complex question can take more than a minute.';

  @override
  String get aiStepThinking => 'Analysing the question';

  @override
  String get aiStepSearching => 'Searching the legal database';

  @override
  String get aiStepReading => 'Studying the legal acts';

  @override
  String get aiStepSelecting => 'Selecting relevant articles';

  @override
  String get aiStepWriting => 'Writing the answer';

  @override
  String get aiStepVerifying => 'Checking the answer against sources';

  @override
  String get aiLabelBadge => 'AI-generated';

  @override
  String get aiLabelText => 'This is not legal advice. Check with a lawyer.';

  @override
  String get aiNotSent => 'Couldn\'t get an answer to the question.';

  @override
  String get aiHeroTitle => 'TH AI';

  @override
  String get aiHeroFree => 'Free · 24/7';

  @override
  String get aiHeroLead =>
      'Instant answers to your legal questions, with references to the law.';

  @override
  String get aiSuggestionsTitle => 'Popular questions';

  @override
  String get aiHistoryTitle => 'Recent chats';

  @override
  String get aiTyping => 'Writing an answer…';

  @override
  String get aiScrollDown => 'Scroll down';

  @override
  String get aiAskHints =>
      'Describe your situation in plain words — Tezkor Himoya understands it and points you to a solution\nDescribe your situation in plain words — Tezkor Himoya understands it\nDescribe your situation in plain words\nDescribe your situation…\nWhat happened?';

  @override
  String get aiFeedbackAsk => 'Was this answer helpful?';

  @override
  String get aiFeedbackThanks => 'Thank you!';

  @override
  String get aiFeedbackUp => 'Helpful';

  @override
  String get aiFeedbackDown => 'Not helpful';

  @override
  String get aiFeedbackTitle => 'Rate the answer';

  @override
  String get aiFeedbackLeadUp =>
      'What did you like? Your rating helps improve TH AI.';

  @override
  String get aiFeedbackLeadDown =>
      'What went wrong? Your rating helps improve TH AI.';

  @override
  String get aiFeedbackReason => 'Reason';

  @override
  String get aiFeedbackReasonPick => 'Choose a reason';

  @override
  String get aiFeedbackComment => 'Comment';

  @override
  String get aiFeedbackCommentHint => 'Add details if you like';

  @override
  String get aiFeedbackSend => 'Send';

  @override
  String get aiFeedbackChange => 'Change rating';

  @override
  String get aiFeedbackReasonHelpful => 'Helpful';

  @override
  String get aiFeedbackReasonAccurate => 'Accurate';

  @override
  String get aiFeedbackReasonSavedTime => 'Saved me time';

  @override
  String get aiFeedbackReasonWrong => 'Wrong information';

  @override
  String get aiFeedbackReasonIncomplete => 'Incomplete';

  @override
  String get aiFeedbackReasonUnclear => 'Unclear';

  @override
  String get aiFeedbackReasonIrrelevant => 'Off topic';

  @override
  String get aiFeedbackReasonSlow => 'Too slow';

  @override
  String get aiFeedbackReasonUnsafe => 'Unsafe advice';

  @override
  String get aiFeedbackReasonOther => 'Other';

  @override
  String get aiWorkAskAi => 'Ask TH AI';

  @override
  String get aiWorkQueueAi => 'TH AI: review the queue';

  @override
  String get aiWorkAiMade => 'Prepared by AI';

  @override
  String get aiWorkShare => 'Share';

  @override
  String get aiWorkChoosePlan => 'Choose a plan';

  @override
  String get aiWorkCaseTools => 'AI tools';

  @override
  String get aiWorkCaseToolsSummary =>
      'Summary, chronology, questions and more';

  @override
  String get aiWorkCaseToolsLead =>
      'Based only on this case\'s materials; personal data is masked before it reaches the external AI.';

  @override
  String get aiWorkCaseToolSummary => 'Case summary';

  @override
  String get aiWorkCaseToolChronology => 'Chronology';

  @override
  String get aiWorkCaseToolMissingDocs => 'Missing documents';

  @override
  String get aiWorkCaseToolQuestions => 'Questions for the client';

  @override
  String get aiWorkCaseToolCompare => 'Compare versions';

  @override
  String get aiWorkCaseToolRunning => 'Working…';

  @override
  String aiWorkCaseToolApproved(String date) {
    return 'Approved · $date';
  }

  @override
  String get aiWorkCaseToolDraft => 'Not approved yet';

  @override
  String get aiWorkCaseEditHint => 'Edit the text and approve it.';

  @override
  String get aiWorkCaseApprove => 'Approve';

  @override
  String get aiWorkCaseSaved => 'The result is approved and saved';

  @override
  String get aiWorkCaseSaveError =>
      'The result could not be saved. Please try again.';

  @override
  String get aiWorkCaseRegenerate => 'Prepare again';

  @override
  String get aiWorkCaseError => 'Could not get the AI result.';

  @override
  String get aiWorkCaseErrQuota =>
      'The AI request limit is used up. Choose a plan to continue.';

  @override
  String get aiWorkCaseErrDenied => 'AI tools are not allowed for this case.';

  @override
  String get aiWorkCaseErrRate =>
      'Too many requests. Please try again a bit later.';

  @override
  String get aiWorkCaseEmptyResult =>
      'The AI returned an empty result. Prepare it again a bit later.';

  @override
  String get aiWorkSearchOrders =>
      'Service, case number or client\nService or client\nSearch';

  @override
  String get aiWorkSearchUrgent =>
      'Client, case number, need or service\nClient, number or service\nSearch';

  @override
  String get aiWorkSearchDocs =>
      'Client, document or service\nClient or document\nSearch';

  @override
  String get aiWorkSearchCases =>
      'Client, case type, number or next step\nClient, case type or number\nSearch';

  @override
  String get aiWorkSearchClear => 'Clear search';

  @override
  String get aiWorkFilters => 'Filters';

  @override
  String aiWorkFiltersCount(int n) {
    return 'Filters: $n';
  }

  @override
  String get aiWorkFilterReset => 'Clear filters';

  @override
  String get aiWorkFilterShow => 'Show results';

  @override
  String get aiWorkOwner => 'Taken by';

  @override
  String get aiWorkOwnerAll => 'All';

  @override
  String get aiWorkOwnerFree => 'Not taken';

  @override
  String get aiWorkOwnerMine => 'Taken by me';

  @override
  String get aiWorkOwnerOthers => 'Taken by another advocate';

  @override
  String get aiWorkKind => 'Service type';

  @override
  String get aiWorkKindAll => 'All types';

  @override
  String get aiWorkPeriod => 'Period';

  @override
  String get aiWorkPeriodAll => 'All time';

  @override
  String get aiWorkPeriodToday => 'Today';

  @override
  String get aiWorkPeriodWeek => 'Last 7 days';

  @override
  String get aiWorkPeriodMonth => 'Last 30 days';

  @override
  String get aiWorkSort => 'Sort';

  @override
  String get aiWorkSortAttention => 'By priority';

  @override
  String get aiWorkSortNew => 'Newest first';

  @override
  String get aiWorkSortOld => 'Oldest first';

  @override
  String get aiWorkFlow => 'Work type';

  @override
  String get aiWorkFlowAll => 'All';

  @override
  String get aiWorkDocType => 'Document type';

  @override
  String get aiWorkDocTypeAll => 'All types';

  @override
  String get aiWorkCaseStatus => 'Status';

  @override
  String get aiWorkCaseStatusAll => 'All statuses';

  @override
  String get aiWorkEmptyFiltered => 'Nothing matches the filters';

  @override
  String get aiWorkEmptyFilteredText =>
      'Change or clear the search and filters.';

  @override
  String get aiWorkDoneGroup => 'Completed';

  @override
  String get aiWorkCancelledGroup => 'Cancelled';

  @override
  String get aiWorkDocLate => 'Waiting over 24 hours';

  @override
  String get aiWorkReadOnly =>
      'Read-only: a Tezkor Himoya operator manages this request.';

  @override
  String get aiWorkSourceTitle => 'What should the editor open on?';

  @override
  String get aiWorkSourceLead =>
      'What you pick opens in the editor. Changing the source closes the current editor session.';

  @override
  String get aiWorkSourceError => 'The source could not be changed. Try again.';

  @override
  String get aiWorkSourceClaimFirst =>
      'The work has to be claimed from the pool before the editor opens.';

  @override
  String get aiWorkSourceDocxOnly =>
      'Only a .docx file can be an editable source.';

  @override
  String get aiWorkSourceUploadHint => 'Upload your own .docx file';

  @override
  String get aiWorkSourceTemplate => 'Clean template';

  @override
  String get aiWorkSourceBlank => 'Blank document';

  @override
  String get aiWorkSourceAiDraft => 'AI draft';

  @override
  String get aiWorkSourceAttachment => 'The client\'s file';

  @override
  String get aiWorkSourceUpload => 'Upload my own file';

  @override
  String get aiWorkSourceCurrent => 'Current source';

  @override
  String get aiWorkSourceChanged => 'The editor source was changed';

  @override
  String get aiWorkSourceEntry => 'Editor source';

  @override
  String get aiWorkSourceEmpty =>
      'There are no other sources for this work. You can upload your own file.';

  @override
  String get authTitle => 'Sign in';

  @override
  String get authLoginTitle => 'Log in to Tezkor Himoya';

  @override
  String get authLoginSubtitle => 'Sign in with your phone number';

  @override
  String get authLoginNote =>
      'Your phone and password are used only to sign you in securely.';

  @override
  String get authLoginFailed => 'Wrong phone or password.';

  @override
  String authRetryIn(int seconds) {
    return 'Retry in $seconds s';
  }

  @override
  String get authForgotPassword => 'Forgot password?';

  @override
  String get authNoAccount => 'Don\'t have an account?';

  @override
  String get authCreateAccount => 'Create account';

  @override
  String get authHaveAccount => 'Already have an account?';

  @override
  String get authGoLogin => 'Log in';

  @override
  String get authGuestAi => 'Ask the AI assistant without signing up';

  @override
  String get authServerError =>
      'Something went wrong. Please try again shortly.';

  @override
  String get authTwoFaStartError =>
      'Couldn\'t start verification. Please sign in again.';

  @override
  String get authLoginRequired =>
      'Your account has been created. For security, sign in with two-factor verification.';

  @override
  String get authAccountCreated =>
      'Your account has been created. Sign in with your phone number and password.';

  @override
  String get authPhoneExists =>
      'This phone number is already registered. Please log in.';

  @override
  String get authTwoFaTitle => 'Two-factor verification';

  @override
  String authTwoFaSubtitle(String phone) {
    return 'Enter the code sent to $phone';
  }

  @override
  String get authTwoFaTotpSubtitle =>
      'Enter the 6-digit code from your authenticator app';

  @override
  String get authTwoFaVerify => 'Verify and sign in';

  @override
  String get authTwoFaTimedOut =>
      'Verification timed out. Sign in again, then enter a new code from your app.';

  @override
  String get authTwoFaSignInAgain => 'Sign in again';

  @override
  String get authTwoFaMissing =>
      'There is no verification in progress. Please sign in again.';

  @override
  String get authOtpIncorrect => 'Incorrect code. Please try again.';

  @override
  String get authOtpExpired => 'The code has expired. Request a new one.';

  @override
  String authOtpExpiresIn(String time) {
    return 'Code expires in $time';
  }

  @override
  String authOtpBlockedFor(String time) {
    return 'You can enter a code again in $time.';
  }

  @override
  String get authOtpBlockedTitle => 'Code entry is temporarily blocked';

  @override
  String get authOtpBlockedOver => 'The block has ended';

  @override
  String get authOtpBlockedOverText =>
      'Request a new code. The old one no longer works.';

  @override
  String get authOtpNewCode => 'Get a new code';

  @override
  String get authOtpResend => 'Resend code';

  @override
  String authOtpResendIn(String time) {
    return 'Resend in $time';
  }

  @override
  String get authOtpResent =>
      'A new code has been sent. The previous code no longer works.';

  @override
  String get authOtpResendError =>
      'Couldn\'t resend the code. Please try again shortly.';

  @override
  String get authChannelPickerLabel =>
      'Where should we send your verification code?';

  @override
  String get authChannelPickerHint =>
      'You can change this later in your profile settings.';

  @override
  String get authChannelTelegramBot => 'Tezkor Himoya Telegram bot';

  @override
  String get authChannelTelegramBotDesc =>
      'Receive the code from the Tezkor Himoya Verification Codes bot.';

  @override
  String get authChannelSms => 'SMS';

  @override
  String get authChannelSmsDesc =>
      'Receive the code as an SMS on this phone number.';

  @override
  String get authChannelGateway => 'Telegram Verification Codes';

  @override
  String get authChannelGatewayDesc =>
      'Receive the code through Telegram\'s verification service.';

  @override
  String get authSentToTelegramBot =>
      'The code was sent to the Tezkor Himoya Telegram bot. Open the bot and enter the 6-digit code.';

  @override
  String authSentToSms(String phone) {
    return 'The code was sent by SMS to $phone.';
  }

  @override
  String authSentToGateway(String phone) {
    return 'The code was sent to $phone through Telegram Verification Codes.';
  }

  @override
  String authChannelUnavailable(String method) {
    return 'Couldn\'t send the code through $method. The service is temporarily unavailable. Choose another method or try again shortly.';
  }

  @override
  String get authOtherMethod => 'Get the code another way';

  @override
  String authSendVia(String method) {
    return 'Send via $method';
  }

  @override
  String get authOpenTelegram => 'Get code in Telegram';

  @override
  String get authRoleClient => 'Client';

  @override
  String get authRoleLawyer => 'Lawyer';

  @override
  String get authRoleAdvocate => 'Advocate';

  @override
  String get authFirstName => 'First name';

  @override
  String get authLastName => 'Last name';

  @override
  String get authRegion => 'Region';

  @override
  String get authRegionTashkent => 'Tashkent city';

  @override
  String get authRegionSamarkand => 'Samarkand';

  @override
  String get authRegionFergana => 'Fergana';

  @override
  String get authRegionBukhara => 'Bukhara';

  @override
  String get authRegionNamangan => 'Namangan';

  @override
  String get authRegionAndijan => 'Andijan';

  @override
  String get authRegionKashkadarya => 'Kashkadarya';

  @override
  String get authRegionKhorezm => 'Khorezm';

  @override
  String get authRegionJizzakh => 'Jizzakh';

  @override
  String get authRegionNavoi => 'Navoi';

  @override
  String get authRegionKarakalpakstan => 'Republic of Karakalpakstan';

  @override
  String get authRegionSyrdarya => 'Syrdarya';

  @override
  String get authRegionSurkhandarya => 'Surkhandarya';

  @override
  String get authRegionTashkentRegion => 'Tashkent region';

  @override
  String get authPasswordHint => 'Use at least 8 characters.';

  @override
  String get authStartError => 'Couldn\'t start registration. Try again.';

  @override
  String get authVerifyTitle => 'Verify your phone';

  @override
  String get authPendingTitle => 'Request submitted';

  @override
  String get authPendingHint =>
      'You can sign in once an administrator approves your registration.';

  @override
  String get authPendingToLogin => 'Go to sign in';

  @override
  String get authResetTitle => 'Reset password';

  @override
  String get authResetSubtitle =>
      'Enter your phone number. We\'ll send a verification code.';

  @override
  String get authResetNewPassword => 'New password';

  @override
  String get authResetDone => 'Password updated';

  @override
  String get authResetDoneText => 'You can now sign in with your new password.';

  @override
  String get authResetBackToLogin => 'Back to sign in';

  @override
  String get authResetError => 'Couldn\'t complete. Try again.';

  @override
  String get authStaffText =>
      'This is a staff account. The staff workspace is available only on the website. Open it in your browser.';

  @override
  String get authStaffOpenWeb => 'Open the website';

  @override
  String get authSignOut => 'Sign out';

  @override
  String get authLoginHeadline => 'Sign in to your account';

  @override
  String get authWelcomeTitle => 'Legal help, always at hand';

  @override
  String get authWelcomeSubtitle =>
      'Advocates and lawyers, an AI assistant and the documents you need, all in one app.';

  @override
  String get authOr => 'or';

  @override
  String get authConsentDocsLoading => 'Loading documents…';

  @override
  String get authConsentMissing => 'Accept the documents to continue.';

  @override
  String authChannelSubtitle(String phone) {
    return 'We\'ll send a 6-digit code to verify $phone.';
  }

  @override
  String get authOtpTitle => 'Enter the code';

  @override
  String authRegisterStep(int step, int total) {
    return 'Step $step of $total';
  }

  @override
  String get authRegisterSubtitle =>
      'We\'ll confirm your phone number with a code.';

  @override
  String get authProEntryTitle => 'Are you an advocate or a lawyer?';

  @override
  String get authProEntrySubtitle => 'Offer your services to clients';

  @override
  String get authProAccountAdvocate => 'Advocate account';

  @override
  String get authProAccountLawyer => 'Lawyer account';

  @override
  String get authProChange => 'Change';

  @override
  String get authProSheetTitle => 'What\'s your profession?';

  @override
  String authProSheetRule(String advocate, String lawyer) {
    return 'If you hold an advocate\'s licence, choose “$advocate”; otherwise choose “$lawyer”.';
  }

  @override
  String get authProSheetNote =>
      'After signing up, you\'ll complete your profile and documents. Once Tezkor Himoya reviews them, clients will see your profile.';

  @override
  String get authProStayClient => 'Continue as a client';

  @override
  String authConsentAddedForPro(String terms) {
    return 'Documents for advocates and lawyers were added to the $terms. Review them and tick again.';
  }

  @override
  String get authGetCode => 'Get code';

  @override
  String authGetCodeIn(String time) {
    return 'Get code in $time';
  }

  @override
  String get authOpeningLogin => 'Opening the sign-in page…';

  @override
  String get authConsentTitle => 'I accept the terms';

  @override
  String authConsentText(String docs) {
    return 'I have read and agree to the $docs.';
  }

  @override
  String get authConsentAnd => ' and ';

  @override
  String get authRegisterDoneTitle => 'Account created';

  @override
  String get authSigningIn => 'Signing you in…';

  @override
  String authResetCodeSent(String phone) {
    return 'If $phone is registered, we\'ve sent the code using the method chosen in your account.';
  }

  @override
  String get authResetPasswordTitle => 'Set a new password';

  @override
  String get authResetPasswordSubtitle =>
      'At least 8 characters — make it easy to remember.';

  @override
  String get authResetRepeat => 'Repeat password';

  @override
  String get authResetMismatch => 'Passwords don\'t match';

  @override
  String get authReferralToggle => 'Have an invite code?';

  @override
  String get authReferralCode => 'Invite code';

  @override
  String get authReferralChecking => 'Checking the code';

  @override
  String get authReferralHint => 'No code? Leave it empty.';

  @override
  String authReferralFrom(String name) {
    return 'Invited by $name';
  }

  @override
  String get authReferralNotFound => 'We couldn\'t find this invite code.';

  @override
  String get authReferralFormat => 'The code has at least 3 characters.';

  @override
  String get authRegionInvalid =>
      'Please choose the region from the list again.';

  @override
  String get calendarTitle => 'Calendar';

  @override
  String get calendarAddTooltip => 'New event';

  @override
  String get calendarPrevMonth => 'Previous month';

  @override
  String get calendarNextMonth => 'Next month';

  @override
  String get calendarToday => 'Today';

  @override
  String calendarDayToday(String date) {
    return 'Today, $date';
  }

  @override
  String calendarDayTomorrow(String date) {
    return 'Tomorrow, $date';
  }

  @override
  String get calendarWeekdays => 'Mo,Tu,We,Th,Fr,Sa,Su';

  @override
  String calendarCellEvents(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count events',
      one: '1 event',
    );
    return '$_temp0';
  }

  @override
  String get calendarDayEmpty => 'No events or tasks on this day.';

  @override
  String get calendarAddEvent => 'Add event';

  @override
  String get calendarUpcoming => 'Upcoming';

  @override
  String get calendarEmptyTitle => 'No events yet';

  @override
  String get calendarEmptyText =>
      'Hearings, meetings and deadlines will appear here.';

  @override
  String get calendarTypeHearing => 'Hearing';

  @override
  String get calendarTypeInvestigative => 'Investigative action';

  @override
  String get calendarTypeMeeting => 'Meeting';

  @override
  String get calendarTypeFilingDeadline => 'Filing deadline';

  @override
  String get calendarTypeAppealDeadline => 'Appeal deadline';

  @override
  String get calendarTypeDeadline => 'Deadline';

  @override
  String get calendarTypeOther => 'Event';

  @override
  String get calendarReminderNone => 'No reminder';

  @override
  String get calendarReminderAtStart => 'At the start time';

  @override
  String calendarReminderMinutes(int n) {
    return '$n min before';
  }

  @override
  String calendarReminderHours(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n hours before',
      one: '$n hour before',
    );
    return '$_temp0';
  }

  @override
  String calendarReminderDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n days before',
      one: '$n day before',
    );
    return '$_temp0';
  }

  @override
  String get calendarStatusCancelled => 'Cancelled';

  @override
  String get calendarStatusDone => 'Done';

  @override
  String get calendarActionIcs => 'Add to phone calendar';

  @override
  String get calendarActionCase => 'Open the case';

  @override
  String get calendarActionDelete => 'Delete';

  @override
  String get calendarDeleteTitle => 'Delete the event?';

  @override
  String calendarDeleteText(String title) {
    return '“$title” will be removed from the calendar.';
  }

  @override
  String get calendarDeleted => 'Event deleted';

  @override
  String get calendarDeleteFailed => 'Event not deleted';

  @override
  String get calendarIcsFailed => 'Could not download the .ics file';

  @override
  String get calendarFormTitle => 'New event';

  @override
  String get calendarGroupTime => 'Time';

  @override
  String get calendarGroupMore => 'More';

  @override
  String get calendarFieldType => 'Type';

  @override
  String get calendarFieldTitle => 'Title';

  @override
  String get calendarFieldTitleHint => 'E.g. labour dispute hearing';

  @override
  String get calendarFieldDate => 'Date';

  @override
  String get calendarFieldStart => 'Starts';

  @override
  String get calendarFieldEnd => 'Ends';

  @override
  String get calendarFieldEndNone => 'Not set';

  @override
  String get calendarEndClear => 'Remove the end time';

  @override
  String get calendarFieldLocation => 'Location';

  @override
  String get calendarFieldLocationHint => 'Court or address';

  @override
  String get calendarFieldReminder => 'Reminder';

  @override
  String get calendarFieldCase => 'Case';

  @override
  String get calendarCaseNone => 'Not linked to a case';

  @override
  String get calendarCaseSheet => 'Choose a case';

  @override
  String get calendarCasesFailed => 'Could not load your cases';

  @override
  String get calendarCreated => 'Event added';

  @override
  String get calendarErrTitle => 'Enter the event title';

  @override
  String get calendarErrEnd => 'The end must be after the start';

  @override
  String get calendarCalcTitle => 'Deadline calculator';

  @override
  String get calendarCalcKind => 'Deadline type';

  @override
  String get calendarCalcAppeal => 'Appeal';

  @override
  String get calendarCalcDocument => 'Document filing';

  @override
  String get calendarCalcComplaint => 'Complaint';

  @override
  String get calendarCalcGeneral => 'General';

  @override
  String get calendarCalcRuleMonth => '1 month';

  @override
  String calendarCalcRuleDays(int n) {
    return '$n days';
  }

  @override
  String get calendarCalcBaseDate => 'Base date';

  @override
  String get calendarCalcBaseDateNote => 'Decision or document date';

  @override
  String get calendarCalcPickDate => 'Choose a date';

  @override
  String get calendarCalcEventTitle => 'Calendar entry title';

  @override
  String get calendarCalcEventTitleHint => 'E.g. appeal in the Ivanov case';

  @override
  String get calendarCalcAdd => 'Add to the calendar';

  @override
  String get calendarCalcAddNote => 'Reminder one day before';

  @override
  String get calendarCalcSubmit => 'Calculate';

  @override
  String get calendarCalcResult => 'Deadline';

  @override
  String get calendarCalcAdded => 'Added to the calendar, reminder scheduled.';

  @override
  String get calendarCalcNotAdded => 'Not added to the calendar.';

  @override
  String get calendarCalcError => 'Could not calculate. Check the date.';

  @override
  String get calendarCalcErrBase => 'Choose the base date';

  @override
  String get calendarCalcShow => 'Show in the calendar';

  @override
  String get calendarCaseSelected => 'Selected case';

  @override
  String get calendarEditTitle => 'Edit event';

  @override
  String get calendarFormLead =>
      'Add a hearing, a meeting or a deadline to your calendar.';

  @override
  String get calendarEditLead =>
      'The event updates in your calendar once you save it.';

  @override
  String get calendarSectionType => 'Event type';

  @override
  String get calendarQuickTomorrow => 'Tomorrow';

  @override
  String get calendarQuickWeek => 'In a week';

  @override
  String get calendarDateOther => 'Another date';

  @override
  String get calendarReminderCaption =>
      'How long before the event to remind you';

  @override
  String get calendarActionEdit => 'Edit';

  @override
  String get calendarUpdated => 'Event saved';

  @override
  String get calendarUpcomingMore => 'Show more';

  @override
  String get calendarCalcToolLead =>
      'Work out appeal, complaint and filing deadlines';

  @override
  String get calendarCalcHeroLead =>
      'We count the last day from the date of the decision or document.';

  @override
  String calendarCalcRuleCaption(String rule) {
    return 'Term: $rule';
  }

  @override
  String get calendarAddChoose => 'What to add?';

  @override
  String get calendarAddEventShort => 'Event';

  @override
  String get calendarAddEventLead => 'Hearing, meeting or deadline';

  @override
  String get calendarAddTask => 'Task';

  @override
  String get calendarAddTaskLead => 'For yourself. Also shows in My tasks';

  @override
  String get calendarDayTasks => 'Tasks';

  @override
  String get calendarTaskCreated => 'Task added';

  @override
  String get calendarTaskFailed => 'Couldn\'t update the task';

  @override
  String get calendarAdd => 'Add';

  @override
  String get calendarTaskDone => 'Done';

  @override
  String get calendarTaskReopen => 'Reopen';

  @override
  String get callBackgroundTitle => 'Background effects';

  @override
  String get callBackgroundBlurSection => 'Blur';

  @override
  String get callBackgroundImageSection => 'Backgrounds';

  @override
  String get callBackgroundNone => 'Off';

  @override
  String get callBackgroundBlurLight => 'Light';

  @override
  String get callBackgroundBlurStrong => 'Strong';

  @override
  String get callBackgroundStudio => 'Studio';

  @override
  String get callBackgroundOffice => 'Office';

  @override
  String get callBackgroundBrand => 'Blue';

  @override
  String get callBackgroundWarm => 'Warm';

  @override
  String get callBackgroundOff => 'Off';

  @override
  String get callBackgroundBlurLightName => 'Light blur';

  @override
  String get callBackgroundBlurStrongName => 'Strong blur';

  @override
  String callBackgroundImageName(String name) {
    return 'Background: $name';
  }

  @override
  String get callBackgroundCameraOff =>
      'The background turns on with your camera.';

  @override
  String get callBackgroundBackCamera =>
      'Backgrounds work with the front camera only.';

  @override
  String get callBackgroundFailed =>
      'Couldn\'t apply the background. Try again.';

  @override
  String get callBackgroundPrivate => 'Others don\'t see your room.';

  @override
  String get callBackgroundHint => 'Choose a blur or a background.';

  @override
  String get callQualityVideoPaused =>
      'Weak connection, video is paused for now';

  @override
  String get callQualityVideoBack => 'Connection is back, video is on again';

  @override
  String callQualitySharing(String name) {
    return '$name is sharing their screen';
  }

  @override
  String callQualityScreenOf(String name) {
    return '$name\'s screen';
  }

  @override
  String callQualityCameraOf(String name) {
    return '$name\'s camera';
  }

  @override
  String get callQualityZoomReset => 'Actual size';

  @override
  String get callQualityLayoutGrid => 'Grid view';

  @override
  String get callQualityLayoutSpeaker => 'Speaker view';

  @override
  String get callQualityPin => 'Show large';

  @override
  String get callQualityUnpin => 'Unpin';

  @override
  String get callQualityPinned => 'Pinned';

  @override
  String get callRecordingStart => 'Record';

  @override
  String get callRecordingStop => 'Stop recording';

  @override
  String get callRecordingWaiting => 'Waiting for an answer';

  @override
  String get callRecordingStartTitle => 'Record this call?';

  @override
  String get callRecordingLeadSeller =>
      'Audio only. The client is asked for consent first.';

  @override
  String get callRecordingLeadClient =>
      'Audio only. Recording starts once the lawyer allows it.';

  @override
  String get callRecordingLeadNoClient =>
      'Audio only. Everyone in the call is notified.';

  @override
  String get callRecordingAskConsent => 'Ask for consent';

  @override
  String get callRecordingAskPermission => 'Ask for permission';

  @override
  String get callRecordingStartNow => 'Start recording';

  @override
  String get callRecordingWaitingConsent => 'Waiting for the client\'s consent';

  @override
  String get callRecordingWaitingPermission =>
      'Waiting for the lawyer\'s permission';

  @override
  String get callRecordingWaitingLead =>
      'Audio only. Without an answer, recording won\'t start.';

  @override
  String callRecordingConsentTitle(String name) {
    return '$name wants to record this call';
  }

  @override
  String get callRecordingConsentLead => 'Audio only. Do you agree?';

  @override
  String get callRecordingConsentYes => 'I agree';

  @override
  String get callRecordingConsentNo => 'I don\'t agree';

  @override
  String callRecordingAskTitle(String name) {
    return '$name asks to record';
  }

  @override
  String get callRecordingAskLead => 'Audio only. Everyone is notified.';

  @override
  String get callRecordingAllow => 'Allow';

  @override
  String get callRecordingDeny => 'Deny';

  @override
  String callRecordingSeconds(int s) {
    return '${s}s';
  }

  @override
  String get callRecordingRecording => 'Recording';

  @override
  String callRecordingByOthers(String names) {
    return 'Being recorded by $names';
  }

  @override
  String callRecordingStartedBy(String name) {
    return '$name started recording';
  }

  @override
  String callRecordingStoppedBy(String name) {
    return '$name stopped recording';
  }

  @override
  String callRecordingConsentGiven(String name) {
    return '$name agreed, recording started';
  }

  @override
  String callRecordingConsentRefused(String name) {
    return '$name declined, not recording';
  }

  @override
  String callRecordingRefusedStopped(String name) {
    return '$name declined. Recording stopped and deleted';
  }

  @override
  String callRecordingRefusedDeleted(String name) {
    return '$name declined, the recording was deleted';
  }

  @override
  String callRecordingRefusedDeleteFailed(String name) {
    return '$name declined. Delete the recording in Meeting recordings';
  }

  @override
  String callRecordingAllowedBy(String name) {
    return '$name allowed it, recording started';
  }

  @override
  String callRecordingDeniedBy(String name) {
    return '$name denied the recording';
  }

  @override
  String get callRecordingNoAnswer => 'No answer, recording didn\'t start';

  @override
  String get callRecordingWebClient =>
      'The client is on the website. They only see that the call is being recorded';

  @override
  String get callRecordingNeedApprover =>
      'A lawyer\'s permission is needed. No lawyer is in the call';

  @override
  String get callRecordingNotifyFailed =>
      'Couldn\'t notify the participants, recording didn\'t start';

  @override
  String get callRecordingCallOver =>
      'The call has ended, recording didn\'t start';

  @override
  String get callRecordingFailed => 'Couldn\'t record. Try again.';

  @override
  String get callRecordingNoAudio => 'No audio, recording stopped';

  @override
  String get callRecordingTooShort => 'Too short, not saved';

  @override
  String get callRecordingDiskFull =>
      'Storage full. Recording stopped and saved';

  @override
  String get callRecordingLimit =>
      'The 4-hour recording limit was reached. Recording stopped and saved';

  @override
  String get callRecordingStopTitle => 'Stop recording?';

  @override
  String get callRecordingStopLead => 'You\'ll find it in Meeting recordings.';

  @override
  String get callRecordingStopConfirm => 'Stop and save';

  @override
  String get callRecordingKeep => 'Keep recording';

  @override
  String get callRecordingSaved => 'Recording saved';

  @override
  String get callRecordingSavedWhere => 'In Meeting recordings';

  @override
  String callRecordingSavedAfterCall(String duration) {
    return 'Meeting recording saved · $duration';
  }

  @override
  String get callRecordingShare => 'Share';

  @override
  String get callRecordingOpen => 'Open';

  @override
  String get callRecordingNewcomer => 'This call is being recorded';

  @override
  String get callRecordingA11y => 'Recording';

  @override
  String get callRecordingLateTitle => 'This meeting is being recorded';

  @override
  String get callRecordingLateLead =>
      'To speak or turn on your camera, agree to the recording.';

  @override
  String get callRecordingLateFailed =>
      'Your answer didn\'t go through. Please try again.';

  @override
  String get callRingMissed => 'Missed call';

  @override
  String callRingMissedFrom(String name) {
    return 'Missed call: $name';
  }

  @override
  String get callRingSupport => 'Tezkor Himoya support';

  @override
  String callRingMeetingMissed(String name) {
    return 'The meeting is still on. $name invited you.';
  }

  @override
  String get callRingMeetingMissedNoName =>
      'The meeting is still on. You have not joined yet.';

  @override
  String callRoomTimeLeft(String time) {
    return '$time left';
  }

  @override
  String callRoomPausedTime(String time) {
    return 'Paused · $time';
  }

  @override
  String get callRoomTimeWarning => '2 minutes left in the meeting';

  @override
  String get callRoomTimeWarningHost =>
      '2 minutes left in the meeting. Extend it under More.';

  @override
  String get callRoomTimeUp => 'The meeting time is over';

  @override
  String get callRoomLiveLeft => 'left';

  @override
  String get callRoomLivePaused => 'paused';

  @override
  String get callRoomPausedShort => 'Paused';

  @override
  String get callRoomMore => 'More';

  @override
  String callRoomPeopleCount(int n) {
    return 'Participants · $n';
  }

  @override
  String get callRoomPeopleTitle => 'Participants';

  @override
  String get callRoomInvite => 'Add people';

  @override
  String callRoomPause(int n) {
    return 'Pause · $n min';
  }

  @override
  String get callRoomPauseHint =>
      'The clock stops, microphones and cameras go off';

  @override
  String get callRoomResume => 'Resume';

  @override
  String get callRoomResumeHint => 'The clock starts again';

  @override
  String callRoomFreeExtend(int n) {
    return '+$n min free';
  }

  @override
  String get callRoomFreeExtendHint => 'Once, at no charge';

  @override
  String get callRoomPaidExtend => 'Extend the meeting';

  @override
  String callRoomPaidExtendHint(String price) {
    return '$price per minute · paid by the client';
  }

  @override
  String get callRoomPaidExtendPaused =>
      'The meeting is paused. Resume it first';

  @override
  String get callRoomEndAll => 'End for everyone';

  @override
  String get callRoomEndAllHint => 'The meeting closes for all participants';

  @override
  String get callRoomLeave => 'Leave the meeting';

  @override
  String get callRoomLeaveHint => 'It goes on for the others';

  @override
  String get callRoomPausedToast => 'Meeting on hold, the clock has stopped.';

  @override
  String get callRoomExtendedToast => 'Meeting extended.';

  @override
  String get callRoomFreeUsed => 'The free extension has already been used.';

  @override
  String get callRoomActionGone => 'This action isn\'t available to you.';

  @override
  String get callRoomPauseError => 'Couldn\'t hold the meeting.';

  @override
  String get callRoomResumeError => 'Couldn\'t resume the meeting.';

  @override
  String get callRoomExtendError => 'Couldn\'t extend the meeting.';

  @override
  String get callRoomExtendTitle => 'Extend the meeting';

  @override
  String get callRoomExtendLead =>
      'The client pays with Click or ATMOS. The meeting is held until they answer. With no answer in 5 minutes it continues with the time it has left.';

  @override
  String callRoomMinutes(int n) {
    return '$n min';
  }

  @override
  String callRoomPricePerMinute(String price) {
    return '$price per minute';
  }

  @override
  String callRoomTotal(String amount) {
    return 'Total: $amount';
  }

  @override
  String get callRoomExtendAsk => 'Request payment';

  @override
  String get callRoomExtWaitTitle => 'Waiting for the client';

  @override
  String callRoomExtWaitLead(int minutes, String amount) {
    return 'A payment of $amount was requested to extend the meeting by $minutes min. The client pays with Click or ATMOS.';
  }

  @override
  String get callRoomExtExpiry =>
      'With no answer in 5 minutes the meeting continues with the time it has left.';

  @override
  String callRoomExtLeft(String time) {
    return 'Time left to answer: $time';
  }

  @override
  String get callRoomExtAskTitle => 'Extension requested';

  @override
  String callRoomExtAskLead(int minutes, String amount) {
    return 'The advocate wants to extend the meeting by $minutes min. It costs $amount.';
  }

  @override
  String get callRoomExtAskNote =>
      'If you confirm, the payment page opens. You pay with Click or ATMOS.';

  @override
  String get callRoomExtConfirm => 'Confirm';

  @override
  String get callRoomExtDecline => 'Decline';

  @override
  String get callRoomExtYesNote =>
      'Your answer reached the advocate. The meeting carries on once the payment is confirmed.';

  @override
  String get callRoomExtNoNote =>
      'You declined. The meeting continues with the time it has left.';

  @override
  String get callRoomExtPeerYes =>
      'The client confirmed the extension. The payment is pending.';

  @override
  String get callRoomExtPeerNo => 'The client declined the extension.';

  @override
  String get callRoomExtSendFailed =>
      'Your answer wasn\'t sent. Please try again.';

  @override
  String get callRoomExtPayOpened =>
      'The payment page is open. The meeting carries on once the payment is confirmed.';

  @override
  String get callRoomExtPayReopen => 'Open the payment page again';

  @override
  String get callRoomExtPaid => 'Payment received. The meeting carries on.';

  @override
  String get callRoomExtPayLinkMissing =>
      'The payment page couldn\'t be opened. Please contact support.';

  @override
  String callRoomExtPayLeft(String time) {
    return 'Time left to pay: $time';
  }

  @override
  String get callRoomHost => 'Host';

  @override
  String get callRoomStatusLive => 'Connected';

  @override
  String get callRoomStatusInvited => 'Invited';

  @override
  String get callRoomStatusLeft => 'Left';

  @override
  String get callRoomStatusDeclined => 'Declined';

  @override
  String get callRoomStatusRemoved => 'Removed';

  @override
  String get callRoomStatusSpeaking => 'Speaking';

  @override
  String callRoomYouSuffix(String name) {
    return '$name (you)';
  }

  @override
  String get callRoomMute => 'Mute';

  @override
  String get callRoomUnmute => 'Unmute';

  @override
  String get callRoomRemove => 'Remove';

  @override
  String callRoomRemoveTitle(String name) {
    return 'Remove $name from the meeting?';
  }

  @override
  String get callRoomRemoveLead =>
      'They won\'t be able to rejoin this meeting.';

  @override
  String get callRoomPeopleEmpty => 'No one has joined yet';

  @override
  String get callRoomMicOn => 'Microphone on';

  @override
  String get callRoomActionFailed => 'Couldn\'t do that. Please try again.';

  @override
  String get callRoomInviteTitle => 'Add people';

  @override
  String get callRoomInviteSearch => 'Name, phone or Tezkor Himoya ID';

  @override
  String get callRoomInviteStart =>
      'Who would you like to invite? Type a name, phone or Tezkor Himoya ID.';

  @override
  String get callRoomInviteEmpty => 'No one found';

  @override
  String get callRoomInviteSend => 'Send invite';

  @override
  String callRoomInviteSendN(int n) {
    return 'Send invites · $n';
  }

  @override
  String get callRoomInviteSent => 'Invite sent';

  @override
  String get callRoomInviteFailed => 'Invite not sent';

  @override
  String callRoomInviteFailedN(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n invites weren\'t sent',
      one: '$n invite wasn\'t sent',
    );
    return '$_temp0';
  }

  @override
  String get callRoomRoleClient => 'Your client';

  @override
  String get callRoomRoleAdvokat => 'Advocate';

  @override
  String get callRoomRoleYurist => 'Lawyer';

  @override
  String get callRoomRoleOperator => 'Tezkor Himoya staff';

  @override
  String get callRoomChatTitle => 'Meeting chat';

  @override
  String get callRoomChatEmpty =>
      'No messages yet. Chat right inside the meeting.';

  @override
  String get callRoomChatHint => 'Write a message…';

  @override
  String get callRoomChatContacts =>
      'Contact details (phone, email, links, Telegram) can\'t be sent. Contact stays inside Tezkor Himoya.';

  @override
  String get callRoomChatFailed => 'Message not sent. Please try again.';

  @override
  String get callRoomRoomChat => 'Open the room chat';

  @override
  String get callRoomRoomChatHint => 'Files and message history are kept';

  @override
  String callRoomUnread(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n new messages',
      one: '$n new message',
    );
    return '$_temp0';
  }

  @override
  String get callsTitle => 'Call';

  @override
  String get callsSomeone => 'Someone';

  @override
  String get callsIncomingAudio => 'Incoming call';

  @override
  String get callsIncomingVideo => 'Incoming video call';

  @override
  String get callsIncomingMeet => 'Video meeting invite';

  @override
  String get callsIncomingMeetAudio => 'Audio meeting invite';

  @override
  String get callsAccept => 'Accept';

  @override
  String get callsDecline => 'Decline';

  @override
  String get callsConnecting => 'Connecting…';

  @override
  String get callsRinging => 'Ringing…';

  @override
  String get callsWaitingOthers => 'Waiting for others to join…';

  @override
  String get callsLive => 'Connected';

  @override
  String get callsReconnecting => 'Reconnecting…';

  @override
  String get callsEnded => 'Call ended';

  @override
  String get callsError => 'Connection problem';

  @override
  String get callsMicMute => 'Mute microphone';

  @override
  String get callsMicUnmute => 'Unmute microphone';

  @override
  String get callsCamOn => 'Turn camera on';

  @override
  String get callsCamOff => 'Turn camera off';

  @override
  String get callsCamUpgrade => 'Turn on video';

  @override
  String get callsSwitchCam => 'Switch camera';

  @override
  String get callsSpeakerOn => 'Turn speaker on';

  @override
  String get callsSpeakerOff => 'Turn speaker off';

  @override
  String get callsEnd => 'End call';

  @override
  String get callsEndConfirm => 'End the call?';

  @override
  String get callsMicDenied =>
      'Microphone access was denied. Allow the microphone for Tezkor Himoya in your phone settings.';

  @override
  String get callsCamDenied =>
      'Camera access was denied. Allow the camera for Tezkor Himoya in your phone settings.';

  @override
  String get callsMicOff => 'Microphone off';

  @override
  String callsDeclinedBy(String name) {
    return '$name declined the call';
  }

  @override
  String callsEmptyEnding(int s) {
    return 'The other side left. The meeting ends in $s s';
  }

  @override
  String get callsYou => 'You';

  @override
  String get callsModeAudio => 'Audio';

  @override
  String get callsModeVideo => 'Video';

  @override
  String get callsUpgradedToVideo => 'The call switched to video.';

  @override
  String get callsCamOffState => 'Camera off';

  @override
  String callsNoAnswer(String name) {
    return '$name declined the call. End the call and try again later, or write in the chat.';
  }

  @override
  String get callsPaused =>
      'Meeting on hold, the clock has stopped. Your microphone and camera come back on when it resumes.';

  @override
  String get callsResumed => 'The meeting is running again.';

  @override
  String get callsMutedByHost => 'The host muted you';

  @override
  String get callsLiveAudio => 'Audio call';

  @override
  String get callsLiveVideo => 'Video call';

  @override
  String get callsDropped =>
      'The connection dropped. The call is still on, and you can reconnect.';

  @override
  String get callsBackToCall => 'Back to call';

  @override
  String callsBackToCallTime(String time) {
    return 'Back to call · $time';
  }

  @override
  String get callsKindAudio => 'Tezkor Himoya · audio call';

  @override
  String get callsKindVideo => 'Tezkor Himoya · video call';

  @override
  String get callsMessage => 'Message';

  @override
  String get callsNoCamera => 'No camera';

  @override
  String get callsMute => 'Mute';

  @override
  String get callsSpeaker => 'Speaker';

  @override
  String get callsAudioOut => 'Audio';

  @override
  String get callsChat => 'Chat';

  @override
  String get callsMinimize => 'Minimize';

  @override
  String callsEndedTime(String time) {
    return 'Call ended · $time';
  }

  @override
  String get callsNoReply => 'No answer';

  @override
  String get callsRejected => 'Declined';

  @override
  String get callsLost => 'Connection lost';

  @override
  String get callsCantConnect => 'Couldn\'t connect';

  @override
  String get callsReconnect => 'Reconnect';

  @override
  String get callsReconnectingHint => 'The call is still on, please wait';

  @override
  String get callsRouteTitle => 'Where should the sound play?';

  @override
  String get callsRouteHeadset => 'Headphones';

  @override
  String get callsEndsCurrent => 'ends the current call';

  @override
  String callsJoined(String name) {
    return '$name joined';
  }

  @override
  String callsLeft(String name) {
    return '$name left';
  }

  @override
  String get callsDroppedHint => 'The call is still on, and you can reconnect.';

  @override
  String get callsUnlock => 'Unlock';

  @override
  String get callsReplyTitle => 'Reply with a message';

  @override
  String get callsReplyHint =>
      'The call is declined and the message goes to the chat';

  @override
  String get callsReplyBusy => 'Can\'t talk right now.';

  @override
  String get callsReplyLater => 'I\'ll call you back later.';

  @override
  String get callsReplyWrite => 'Please write in the chat.';

  @override
  String get callsReplyCustom => 'Other message…';

  @override
  String get chatTitle => 'Messages';

  @override
  String get chatRoomTitle => 'Private chat';

  @override
  String get chatSecured => 'Secured by Tezkor Himoya';

  @override
  String get chatConnecting => 'Connecting…';

  @override
  String get chatReconnecting => 'Reconnecting…';

  @override
  String chatParticipants(int count) {
    return '$count participants';
  }

  @override
  String get chatSearchHint => 'Search chats';

  @override
  String get chatFilterAll => 'All';

  @override
  String get chatFilterUnread => 'Unread';

  @override
  String get chatListNoMatch => 'Nothing found. Try another name or number.';

  @override
  String get chatUnreadEmpty => 'Nothing unread. Every conversation is read.';

  @override
  String get chatNoMessages => 'No messages yet';

  @override
  String get chatOpenToRead => 'Open the chat to read';

  @override
  String get chatHiddenMessage => 'Hidden message';

  @override
  String get chatYouPrefix => 'You:';

  @override
  String chatRoomFallback(int n) {
    return 'Chat #$n';
  }

  @override
  String chatUnreadCount(int n) {
    return '$n unread';
  }

  @override
  String get chatToday => 'Today';

  @override
  String get chatYesterday => 'Yesterday';

  @override
  String get chatVoiceNote => 'Voice message';

  @override
  String get chatCallStarted => 'Video call started';

  @override
  String get chatFileGeneric => 'File';

  @override
  String get chatImageGeneric => 'Photo';

  @override
  String get chatPlaceholder => 'Write a message…';

  @override
  String get chatCaptionHint => 'Add a caption (optional)…';

  @override
  String get chatSend => 'Send';

  @override
  String get chatSafetyNote =>
      'Sharing phone numbers, Telegram or external links is blocked. Keep everything on Tezkor Himoya.';

  @override
  String get chatAttach => 'Attach a file';

  @override
  String get chatAttachMedia => 'Photo or video';

  @override
  String get chatAttachDoc => 'Document or file';

  @override
  String get chatAttachSending => 'Sending…';

  @override
  String get chatAttachLoading => 'Loading…';

  @override
  String get chatAttachFailed => 'Couldn\'t send the file. Please try again.';

  @override
  String chatAttachTooBig(int mb) {
    return 'Files can be up to $mb MB.';
  }

  @override
  String get chatAttachType =>
      'This file type can\'t be sent. Send PDF, Word, Excel, text, photos, audio, MP4/MOV video or ZIP.';

  @override
  String chatAttachQuota(String quota, String used) {
    return 'Your file storage is full: $used of $quota used.';
  }

  @override
  String get chatAttachBroken => 'The file is damaged and can\'t be sent.';

  @override
  String get chatAttachDownload => 'Download';

  @override
  String chatTrayTitle(int n) {
    return '$n files ready';
  }

  @override
  String get chatTrayClear => 'Clear';

  @override
  String get chatImageOpen => 'Open the image';

  @override
  String get chatReply => 'Reply';

  @override
  String chatReplyingTo(String name) {
    return 'Replying to $name';
  }

  @override
  String get chatReplyCancel => 'Cancel reply';

  @override
  String get chatCopy => 'Copy';

  @override
  String get chatCopied => 'Text copied';

  @override
  String get chatRetrySend => 'Send again';

  @override
  String get chatDiscard => 'Remove';

  @override
  String get chatSendFailed => 'Not sent';

  @override
  String get chatBlocked => 'This message was blocked.';

  @override
  String get chatHiddenContent => 'Message text is hidden';

  @override
  String get chatHiddenQuote => 'Hidden message';

  @override
  String get chatUnknownSender => 'Participant';

  @override
  String get chatNoticeSystem => 'System message';

  @override
  String get chatNoticeResult => 'Result';

  @override
  String get chatFinished =>
      'This chat is finished. No new messages can be sent';

  @override
  String get chatReadOnly =>
      'This chat is closed. You can read the history, but no new messages, files or calls';

  @override
  String get chatPrivateRoom => 'This chat isn\'t open to you';

  @override
  String get chatWsSessionExpired =>
      'Your session expired and the message wasn\'t sent. Sign in again.';

  @override
  String get chatWsForbidden =>
      'You aren\'t allowed to send messages in this chat.';

  @override
  String get chatWsSendFailed => 'The message wasn\'t sent. Try again.';

  @override
  String get chatAudioCall => 'Audio call';

  @override
  String get chatVideoCall => 'Video call';

  @override
  String get chatCallFailed => 'Couldn\'t start the call. Please try again.';

  @override
  String get chatIncomingCall => 'Incoming call';

  @override
  String get chatCallJoin => 'Join';

  @override
  String get chatCallDismiss => 'Decline';

  @override
  String get chatCallLineStarted => 'Call started';

  @override
  String get chatCallLineEnded => 'Call ended';

  @override
  String get chatCallOver => 'The call has already ended';

  @override
  String get chatCallMissed => 'Missed call';

  @override
  String get chatCallBack => 'Call back';

  @override
  String get chatCallAccept => 'Accept';

  @override
  String get chatCallNoAnswer => 'No answer';

  @override
  String chatCallMinutes(int n) {
    return '$n min';
  }

  @override
  String chatCallSeconds(int n) {
    return '$n sec';
  }

  @override
  String get chatCancellationDiscussion => 'Cancellation discussion';

  @override
  String get chatNotAvailable => 'Messages open once your profile is approved.';

  @override
  String get chatRoleClient => 'Client';

  @override
  String get chatRoleSeller => 'Specialist';

  @override
  String get chatRoleAdvokat => 'Advocate';

  @override
  String get chatRoleYurist => 'Lawyer';

  @override
  String get chatRoleDuty => 'Advocate on duty';

  @override
  String get chatRoleOperator => 'Operator';

  @override
  String get chatStatusClosed => 'Closed';

  @override
  String get chatKindUrgent => 'Urgent advocate';

  @override
  String get chatKindOrder => 'Orders';

  @override
  String get chatKindCase => 'Cases';

  @override
  String get chatKindOther => 'Other';

  @override
  String get chatWorkId => 'Work ID';

  @override
  String get chatServiceTrafficAccidentConsultation =>
      'Road-accident consultation';

  @override
  String get chatServiceExpressVideoConsultation =>
      'Urgent legal advice by video call';

  @override
  String get chatServiceVideoConsultation =>
      'Video consultation with an advocate';

  @override
  String get chatServiceChatConsultation => 'Consultation over chat';

  @override
  String get chatServiceSecondOpinionSingle => 'Second opinion — one advocate';

  @override
  String get chatServiceSecondOpinionGroup =>
      'Second opinion — panel of advocates';

  @override
  String get chatServiceUrgentConsultation => 'Urgent consultation';

  @override
  String get chatUrgentStatusOpenPool => 'In the pool';

  @override
  String get chatUrgentStatusClaimed => 'Claimed';

  @override
  String get chatUrgentStatusScheduled => 'Scheduled';

  @override
  String get chatUrgentStatusInProgress => 'In progress';

  @override
  String get chatUrgentStatusMeetingActive => 'Meeting live';

  @override
  String get chatUrgentStatusCompleted => 'Completed';

  @override
  String get chatUrgentStatusCancelled => 'Cancelled';

  @override
  String get chatUrgentStatusExpired => 'Expired';

  @override
  String get chatComplete => 'Complete chat';

  @override
  String get chatCompleteConfirm =>
      'Complete this chat? No new messages can be sent afterwards.';

  @override
  String get chatCompleteSummary => 'Summary';

  @override
  String get chatCompleteSummaryHint =>
      'The group chat consultation is finished.';

  @override
  String get chatCompleteSubmit => 'Complete';

  @override
  String get chatCompletedOk => 'Chat completed';

  @override
  String get chatCompleteFailed => 'Could not complete the chat';

  @override
  String get chatRateWork => 'Rate the work';

  @override
  String get chatRateLead =>
      'You can leave a rating for 15 minutes after it is completed.';

  @override
  String get chatListEmptyTitle => 'No conversations yet';

  @override
  String get chatListEmptyText =>
      'Start one by ordering a service or choosing a specialist.';

  @override
  String get chatEmptyTitle => 'Start the conversation';

  @override
  String get chatEmptyText =>
      'This is the start of your private, protected conversation.';

  @override
  String get chatFindSpecialist => 'Find a specialist';

  @override
  String get chatScrollDown => 'Latest messages';

  @override
  String get chatCallEndCurrentTitle => 'Your current call will end';

  @override
  String get chatCallEndCurrentText =>
      'Only one call at a time. Starting a new one ends the current conversation.';

  @override
  String get chatCallEndCurrentConfirm => 'End and call';

  @override
  String get chatMessageTitle => 'Message';

  @override
  String get chatCompleteSummaryHelp =>
      'Optional. The client keeps the summary as the result.';

  @override
  String get chatCompleteBusy => 'Completing…';

  @override
  String get chatMenuPin => 'Pin';

  @override
  String get chatMenuUnpin => 'Unpin';

  @override
  String get chatMenuMute => 'Mute';

  @override
  String get chatMenuUnmute => 'Unmute';

  @override
  String get chatMenuRead => 'Mark as read';

  @override
  String get chatMenuArchive => 'Archive';

  @override
  String get chatMenuUnarchive => 'Unarchive';

  @override
  String get chatMenuDelete => 'Delete chat';

  @override
  String get chatMenuSelect => 'Select';

  @override
  String get chatSwipeMute => 'Mute';

  @override
  String get chatSwipeUnmute => 'Unmute';

  @override
  String get chatSwipeDelete => 'Delete';

  @override
  String get chatSwipeArchive => 'Archive';

  @override
  String get chatSwipeUnarchive => 'Unarchive';

  @override
  String get chatSwipeRead => 'Read';

  @override
  String get chatSwipePin => 'Pin';

  @override
  String get chatSwipeUnpin => 'Unpin';

  @override
  String get chatMuteTitle => 'Mute';

  @override
  String get chatMuteLead =>
      'New messages from this chat won\'t add to the total count. The chat stays in the list.';

  @override
  String get chatMuteHour => 'For 1 hour';

  @override
  String get chatMute8h => 'For 8 hours';

  @override
  String get chatMuteDay => 'For 1 day';

  @override
  String get chatMuteForever => 'Always';

  @override
  String get chatMuted => 'Chat muted';

  @override
  String get chatUnmuted => 'Chat unmuted';

  @override
  String get chatPinFull => 'You can pin up to 5 chats';

  @override
  String get chatArchived => 'Chat archived';

  @override
  String get chatUnarchived => 'Chat unarchived';

  @override
  String get chatUndo => 'Undo';

  @override
  String get chatArchiveTitle => 'Archive';

  @override
  String get chatArchiveEmpty =>
      'The archive is empty. Swipe a chat left or press and hold it to archive it.';

  @override
  String chatArchiveCount(int count) {
    return '$count chats';
  }

  @override
  String chatSelectedCount(int count) {
    return '$count selected';
  }

  @override
  String get chatSelectDone => 'Done';

  @override
  String get chatMarkedRead => 'Marked as read';

  @override
  String get chatMenuDeleteForMe => 'Delete for me';

  @override
  String get chatDeleteMineTitle => 'Delete this message?';

  @override
  String get chatMessageDeleted => 'Message deleted';

  @override
  String get chatVoiceSlideCancel => 'Slide to cancel';

  @override
  String get chatVoiceHoldHint => 'Hold the button to record a voice message';

  @override
  String get chatMenuForward => 'Forward to another chat';

  @override
  String get chatMenuPinMessage => 'Pin message';

  @override
  String get chatMenuUnpinMessage => 'Unpin';

  @override
  String get chatPinnedMessage => 'Pinned message';

  @override
  String get chatForwardTitle => 'Forward to which chat?';

  @override
  String get chatForwarded => 'Message sent';

  @override
  String get chatForwardOpen => 'Open';

  @override
  String get chatForwardNone => 'Only text messages can be forwarded';

  @override
  String get chatForwardNoRooms => 'There is no other open chat to send to';

  @override
  String chatSelectedMessages(int count) {
    return '$count selected';
  }

  @override
  String chatDeleteMineTitleMany(int count) {
    return 'Delete $count messages?';
  }

  @override
  String get chatEdited => 'edited';

  @override
  String get chatMessageDeletedPlaceholder => 'Message deleted';

  @override
  String get chatMenuEdit => 'Edit';

  @override
  String get chatMenuDelete2 => 'Delete';

  @override
  String get chatDeleteForEveryone => 'Delete for everyone';

  @override
  String get chatDeleteForMe => 'Delete for me';

  @override
  String get chatDeleteChooseLead =>
      '«For everyone» — the other person won\'t see it either. «For me» — it\'s hidden only for you.';

  @override
  String get chatEditing => 'Editing';

  @override
  String get chatEditSaved => 'Message edited';

  @override
  String get chatEditFailed => 'Couldn\'t edit';

  @override
  String get chatDeleteFailed => 'Couldn\'t delete';

  @override
  String get chatTyping => 'typing…';

  @override
  String chatTypingNamed(String name) {
    return '$name is typing…';
  }

  @override
  String get chatPresenceOnline => 'online';

  @override
  String chatPresenceSeenAt(String time) {
    return 'last seen $time';
  }

  @override
  String chatPresenceSeenYesterday(String time) {
    return 'last seen yesterday at $time';
  }

  @override
  String get chatPresenceRecently => 'last seen recently';

  @override
  String get chatPresenceThisWeek => 'last seen this week';

  @override
  String get chatPresenceLongAgo => 'last seen a long time ago';

  @override
  String get chatAiSuggest => 'TH AI reply drafts';

  @override
  String get chatAiSuggestLoading => 'TH AI is preparing reply drafts…';

  @override
  String get chatAiSuggestHint =>
      'Pick a draft — it goes into the message field, edit and send it yourself.';

  @override
  String get chatAiSuggestClose => 'Close';

  @override
  String get chatAttachRecents => 'Recents';

  @override
  String get chatAttachGallery => 'Gallery';

  @override
  String get chatAttachFile => 'File';

  @override
  String get chatAttachScanShort => 'Scan';

  @override
  String get chatAttachAskDoc => 'Request a document';

  @override
  String chatAttachSendN(int n) {
    return 'Send · $n';
  }

  @override
  String get chatAttachNoAccessTitle => 'No access to photos';

  @override
  String get chatAttachNoAccessText =>
      'Allow photo access in Settings to send pictures.';

  @override
  String get chatAttachOpenGallery => 'Open gallery';

  @override
  String get chatAttachMorePhotos => 'Select more photos';

  @override
  String get chatAttachEmpty => 'No photos in the gallery';

  @override
  String chatAttachLimit(int n) {
    return 'Up to $n at a time';
  }

  @override
  String get chatAttachSelected => 'Selected';

  @override
  String get chatProfileOpen => 'Contact info';

  @override
  String get chatProfileCall => 'Call';

  @override
  String get chatProfileVideo => 'Video';

  @override
  String get chatProfileMore => 'More';

  @override
  String get chatProfileRole => 'Role';

  @override
  String get chatProfileOrder => 'Order';

  @override
  String get chatProfileRequest => 'Request';

  @override
  String get chatProfileSecurity => 'Security';

  @override
  String get chatProfileSecuredNote =>
      'Phone numbers and links are not sent in this chat';

  @override
  String get chatProfileFinished => 'This chat has ended';

  @override
  String get chatProfileLawyerPage => 'View profile';

  @override
  String get chatProfileClientCard => 'Client card';

  @override
  String get chatProfileMembers => 'Members';

  @override
  String get chatProfileYouTag => 'you';

  @override
  String get chatSharedMedia => 'Media';

  @override
  String get chatSharedFiles => 'Files';

  @override
  String get chatSharedVoice => 'Voice';

  @override
  String get chatSharedEmpty =>
      'No photos, files or voice messages in this chat yet';

  @override
  String get chatSearchInChat => 'Search this chat';

  @override
  String chatSearchCount(int index, int count) {
    return '$index of $count';
  }

  @override
  String get chatSearchNone => 'No results';

  @override
  String get chatSearchOlder => 'Older';

  @override
  String get chatSearchNewer => 'Newer';

  @override
  String get chatProfileCase => 'CASE';

  @override
  String get chatAttachMyDocs => 'My documents';

  @override
  String get chatMyDocsLead =>
      'Pick a document. It\'s added to your message before sending.';

  @override
  String get chatMyDocsScans => 'Scans';

  @override
  String get chatMyDocsFiles => 'My files';

  @override
  String get chatMyDocsLegal => 'My legal documents';

  @override
  String get chatMyDocsEmpty => 'No documents yet';

  @override
  String get chatMyDocsEmptyText =>
      'Your scans and documents in Tezkor Himoya will appear here.';

  @override
  String get chatMyDocsLoadError => 'Couldn\'t load documents';

  @override
  String get chatMyDocsFetchError =>
      'Couldn\'t get the file. Please try again.';

  @override
  String get chatToolsCamera => 'Camera';

  @override
  String get chatToolsScan => 'Scan a document';

  @override
  String get chatToolsScanFile => 'Document scan';

  @override
  String get chatToolsCameraDeniedTitle => 'No camera access';

  @override
  String get chatToolsCameraDeniedText =>
      'To take a photo, allow Tezkor Himoya to use the camera in your phone settings.';

  @override
  String get chatToolsNoCamera => 'No camera found on this phone';

  @override
  String get chatToolsMenu => 'Chat actions';

  @override
  String get chatToolsAutoDelete => 'Auto-delete';

  @override
  String get chatToolsTtlOff => 'Off';

  @override
  String get chatToolsTtl24h => '24 hours';

  @override
  String get chatToolsTtl7d => '7 days';

  @override
  String get chatToolsTtl30d => '30 days';

  @override
  String get chatToolsTtlOffDone => 'Auto-delete is off';

  @override
  String get chatToolsTtl24hDone => 'Messages will be deleted after 24 hours';

  @override
  String get chatToolsTtl7dDone => 'Messages will be deleted after 7 days';

  @override
  String get chatToolsTtl30dDone => 'Messages will be deleted after 30 days';

  @override
  String get chatToolsSettingsFailed => 'Couldn\'t save the setting';

  @override
  String get chatToolsDelete => 'Delete chat';

  @override
  String get chatToolsDeleteTitle => 'Delete this chat?';

  @override
  String get chatToolsDeleteText =>
      'The chat will disappear from your list. Messages stay in the archive for 30 days.';

  @override
  String get chatToolsDeleted => 'Chat deleted';

  @override
  String get chatToolsDeleteFailed => 'Couldn\'t delete the chat';

  @override
  String chatToolsNewMessages(int count) {
    return '$count new';
  }

  @override
  String get chatToolsQuoteOpen => 'Go to the original message';

  @override
  String get chatToolsQuoteMissing =>
      'The original message wasn\'t found. It may have been deleted';

  @override
  String get commonAppName => 'Tezkor Himoya';

  @override
  String get commonRetry => 'Retry';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonConfirm => 'Confirm';

  @override
  String get commonSave => 'Save';

  @override
  String get commonClose => 'Close';

  @override
  String get commonBack => 'Back';

  @override
  String get commonNext => 'Next';

  @override
  String get commonDone => 'Done';

  @override
  String get commonContinue => 'Continue';

  @override
  String get commonSend => 'Send';

  @override
  String get commonDelete => 'Delete';

  @override
  String get commonEdit => 'Edit';

  @override
  String get commonAdd => 'Add';

  @override
  String get commonSearch => 'Search';

  @override
  String get commonFilter => 'Filter';

  @override
  String get commonApply => 'Apply';

  @override
  String get commonReset => 'Reset';

  @override
  String get commonAll => 'All';

  @override
  String get commonYes => 'Yes';

  @override
  String get commonNo => 'No';

  @override
  String get commonOk => 'OK';

  @override
  String get commonLoading => 'Loading…';

  @override
  String get commonLoadMore => 'Load more';

  @override
  String get commonEmpty => 'Nothing found';

  @override
  String get commonNone => 'None';

  @override
  String get commonUntitled => 'Untitled';

  @override
  String get commonRequired => 'Fill in this field';

  @override
  String get commonCopy => 'Copy';

  @override
  String get commonCopied => 'Copied';

  @override
  String get commonDetails => 'Details';

  @override
  String get commonOpen => 'Open';

  @override
  String get commonDownload => 'Download';

  @override
  String get commonAttachFile => 'Attach a file';

  @override
  String get commonFile => 'File';

  @override
  String get commonPhone => 'Phone number';

  @override
  String get commonPassword => 'Password';

  @override
  String get commonPhoneInvalid => 'Enter the full number (9 digits)';

  @override
  String get commonPasswordTooShort =>
      'The password must be at least 8 characters';

  @override
  String get commonOffline =>
      'Your phone isn\'t connected to the internet. Turn on Wi‑Fi or mobile data and try again.';

  @override
  String get commonOfflineTitle => 'No internet connection';

  @override
  String get commonServerError => 'Something went wrong. Please try again.';

  @override
  String get commonServiceUnavailable =>
      'The service is temporarily unavailable. Try again shortly.';

  @override
  String get commonRateLimited =>
      'Too many attempts. Please try again shortly.';

  @override
  String get commonForbidden => 'You don\'t have permission for this action.';

  @override
  String get commonNotFound => 'Nothing was found.';

  @override
  String get commonConflict => 'The status changed, so the data was refreshed.';

  @override
  String get commonLoginRequired => 'Sign in to continue.';

  @override
  String get commonFileTooBig => 'The file is larger than allowed.';

  @override
  String get commonUnsupportedFile =>
      'The file type is not supported, or the file is damaged.';

  @override
  String get commonContactBlocked =>
      'You can\'t share contact details outside the platform. Please keep the conversation here.';

  @override
  String commonRequestId(String id) {
    return 'Request ID: $id';
  }

  @override
  String get commonAccessChanged =>
      'Your access has changed. Actions you can no longer use are hidden.';

  @override
  String get commonPageClosed => 'This section is closed for your account.';

  @override
  String get commonSessionExpired =>
      'Your session ended after a period of inactivity. Please sign in again.';

  @override
  String get commonOtpChannelUnavailable =>
      'Couldn\'t send the verification code: the selected method is temporarily unavailable. Please try again shortly.';

  @override
  String get commonPaymentRequired =>
      'A payment or a plan is needed to continue.';

  @override
  String commonWaitSeconds(int seconds) {
    return 'Try again in $seconds s';
  }

  @override
  String get commonOpenFailed => 'Couldn\'t open the file.';

  @override
  String get commonLinkFailed => 'Couldn\'t open the link.';

  @override
  String get commonDiscardTitle => 'Discard changes?';

  @override
  String get commonDiscardText => 'What you entered will not be saved.';

  @override
  String get commonDiscardConfirm => 'Close without saving';

  @override
  String get commonDiscardCancel => 'Keep editing';

  @override
  String get commonVerified => 'Verified';

  @override
  String get commonStatusActive => 'Active';

  @override
  String get commonStatusCompleted => 'Completed';

  @override
  String get commonStatusCancelled => 'Cancelled';

  @override
  String get commonStatusPending => 'Pending';

  @override
  String get commonErrCategoryNotFound =>
      'This category is no longer available. Choose another one.';

  @override
  String get commonErrSubcategoryNotFound =>
      'This subcategory is no longer available. Choose another one.';

  @override
  String get commonErrSubcategoryMismatch =>
      'This subcategory belongs to a different category. Choose the subcategory again.';

  @override
  String get commonErrExperienceDatesInvalid =>
      'The end date can\'t be before the start date.';

  @override
  String get commonErrExperienceFutureDate => 'A date can\'t be in the future.';

  @override
  String get commonErrEvidenceTooLarge =>
      'The file is larger than 20 MB. Choose a smaller file.';

  @override
  String get commonErrEvidenceType =>
      'This file type is not accepted. Upload a PDF, JPEG, PNG, WebP, DOC or DOCX file.';

  @override
  String get commonUseWebTitle => 'Please use the website';

  @override
  String get commonLanguageUz => 'O\'zbekcha';

  @override
  String get commonLanguageRu => 'Русский';

  @override
  String get commonLanguageEn => 'English';

  @override
  String get commonLanguage => 'App language';

  @override
  String get commonMenu => 'Menu';

  @override
  String get commonSupport => 'Support';

  @override
  String commonUserId(String id) {
    return 'ID $id';
  }

  @override
  String get commonMenuDocuments => 'Prepare a document';

  @override
  String get commonMenuServicesGroup => 'Services';

  @override
  String get commonMenuAccountGroup => 'Account';

  @override
  String get commonMenuHelpGroup => 'Help and documents';

  @override
  String commonAppVersion(String version) {
    return 'Version $version';
  }

  @override
  String get commonClickTitle => 'Pay with Click';

  @override
  String get commonClickPay => 'Pay in Click';

  @override
  String get commonClickReopen => 'Open Click again';

  @override
  String get commonClickCheck => 'Check status';

  @override
  String get commonClickReady => 'The invoice is ready. Open Click to pay.';

  @override
  String get commonClickWaitTitle => 'Payment confirmation is pending';

  @override
  String get commonClickWaitText =>
      'Finish the payment on the Click page that opened. It will show here as soon as the payment is confirmed.';

  @override
  String get commonClickPaid => 'Payment received';

  @override
  String get commonClickErrNotFound =>
      'Payment not found. The order status was refreshed.';

  @override
  String get commonClickRestorePending => 'The payment isn\'t confirmed yet';

  @override
  String get commonClickReceipt => 'Open receipt';

  @override
  String get commonClickExpiredTitle => 'The payment link has expired';

  @override
  String get commonClickExpiredText =>
      'Get a new link. Your order stays as it is.';

  @override
  String get commonClickRenew => 'Get a new link';

  @override
  String get commonClickCancelled => 'Payment cancelled';

  @override
  String get commonClickFailed => 'Payment failed';

  @override
  String get commonClickRefunded => 'Payment refunded';

  @override
  String get commonClickPartlyRefunded => 'Part of the money was refunded';

  @override
  String get commonPayLapsedTitle => 'The payment has expired';

  @override
  String get commonPayLapsedText =>
      'It wasn\'t paid within 48 hours. Start a new payment.';

  @override
  String get commonPayLapsedAction => 'New payment';

  @override
  String get commonPayLapsedClosed =>
      'The order is closed. A new payment can\'t be opened.';

  @override
  String get commonClickTimeout =>
      'No confirmation yet. If you paid in Click, check the status.';

  @override
  String get commonClickLinkFailed =>
      'Couldn\'t open the payment page. Please try again.';

  @override
  String get commonClickErrUnavailable =>
      'Click is temporarily unavailable. Please try again later.';

  @override
  String get commonClickErrRejected =>
      'Click rejected the invoice. Please try again.';

  @override
  String get commonClickErrNotConfigured => 'Click isn\'t available right now.';

  @override
  String get commonClickErrStatusChanged => 'The payment status has changed.';

  @override
  String get commonClickErrCurrency => 'Only payments in UZS are supported.';

  @override
  String get commonClickReceiptFailed => 'Couldn\'t open the receipt.';

  @override
  String get commonAtmosTitle => 'Pay with ATMOS';

  @override
  String get commonAtmosPay => 'Pay in ATMOS';

  @override
  String get commonAtmosReopen => 'Open ATMOS again';

  @override
  String get commonAtmosReady =>
      'The invoice is ready. Open the ATMOS page to pay.';

  @override
  String get commonAtmosWaitText =>
      'Finish the payment on the ATMOS page that opened. It will show here as soon as the payment is confirmed.';

  @override
  String get commonAtmosErrUnavailable =>
      'ATMOS is temporarily unavailable. Please try again later.';

  @override
  String get commonAtmosErrRejected =>
      'ATMOS rejected the invoice. Please try again.';

  @override
  String get commonAtmosErrNotConfigured => 'ATMOS isn\'t available right now.';

  @override
  String get commonPayErrUrlRejected =>
      'The payment page failed the check and wasn\'t opened. Please contact support.';

  @override
  String get commonPayErrFiscal =>
      'Something is wrong with the payment data. Please contact support.';

  @override
  String get commonErrPaymentProvider =>
      'You can pay only with Click or ATMOS. Please try again.';

  @override
  String get commonErrSosMinutesOver =>
      'Your emergency help minutes are used up. They renew every 30 days from the start of your plan.';

  @override
  String commonErrSosMinutesOverOn(String date) {
    return 'Your emergency help minutes are used up. They renew on $date.';
  }

  @override
  String get commonErrPeopleSearchClosed =>
      'People search is closed for your account.';

  @override
  String get commonErrCallNeedsPaidOrder =>
      'Calls and meetings open only in the chat of a paid, active order. Only that order\'s client can join them.';

  @override
  String get commonErrInviteOrderClientOnly =>
      'You can invite only this order\'s client.';

  @override
  String get commonErrRegionInvalid =>
      'Please choose your region from the list again.';

  @override
  String get commonErrReferralInvalid => 'This invite code was not found.';

  @override
  String get commonReceiptTitle => 'Your receipt';

  @override
  String commonReceiptPaidWith(String amount, String method) {
    return '$amount paid with $method';
  }

  @override
  String get commonReceiptPdf => 'Official receipt (PDF)';

  @override
  String get commonReceiptAgain => 'Print again';

  @override
  String get commonReceiptDone => 'Done';

  @override
  String get commonReceiptKind => 'Payment receipt';

  @override
  String get commonReceiptNumber => 'Receipt';

  @override
  String get commonReceiptDate => 'Date';

  @override
  String get commonReceiptOrder => 'Order';

  @override
  String get commonReceiptMethod => 'Paid via';

  @override
  String get commonReceiptMethodCard => 'Card';

  @override
  String get commonReceiptAmount => 'Amount';

  @override
  String get commonReceiptTotal => 'Total';

  @override
  String get commonReceiptStatus => 'Status';

  @override
  String get commonReceiptApproved => 'Approved';

  @override
  String get commonReceiptStamp => 'PAID';

  @override
  String get commonReceiptThanks => 'Thank you for choosing Tezkor Himoya!';

  @override
  String get commonReceiptForPlan => 'Plan payment';

  @override
  String get commonReceiptForChat => 'Private chat';

  @override
  String get commonReceiptForDocument => 'Document preparation';

  @override
  String get commonReceiptForService => 'Legal service';

  @override
  String get commonReceiptForPayment => 'Payment';

  @override
  String get commonImageEditDone => 'Done';

  @override
  String get commonImageEditUndo => 'Undo';

  @override
  String get commonImageEditRedo => 'Redo';

  @override
  String get commonImageEditCrop => 'Crop';

  @override
  String get commonImageEditRotate => 'Rotate';

  @override
  String get commonImageEditDraw => 'Draw';

  @override
  String get commonImageEditRedact => 'Hide';

  @override
  String get commonImageEditFailed => 'Couldn\'t edit the photo';

  @override
  String get commonImageEditAction => 'Edit';

  @override
  String get commonProAiSubscription => 'This works with a TH AI subscription.';

  @override
  String get commonProAiApproval =>
      'This is for approved advocates and lawyers.';

  @override
  String get commonProAiReadOnly =>
      'The chat has ended. No new drafts are prepared.';

  @override
  String get commonProAiMessage =>
      'Drafts can\'t be prepared for this message.';

  @override
  String get commonProAiOrder => 'Order not found.';

  @override
  String get commonProAiInvalid =>
      'The request couldn\'t be completed. Try updating the app.';

  @override
  String get commonProAiFailed => 'TH AI didn\'t respond. Please try again.';

  @override
  String get commonProAiPlans => 'Choose a plan';

  @override
  String get commonProcessing => 'Sending…';

  @override
  String get commonDoneTitle => 'Success!';

  @override
  String get commonDoneNice => 'Nice one!';

  @override
  String commonNumberCopy(String number) {
    return 'Number: $number. Copy';
  }

  @override
  String get commonErrUrgentCallActive =>
      'You already have an active call. End it first, then send a new request.';

  @override
  String commonErrUrgentTooMany(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Too many requests. Try again in $minutes minutes.',
      one: 'Too many requests. Try again in $minutes minute.',
    );
    return '$_temp0';
  }

  @override
  String get commonErrFamilySeats =>
      'Your plan has no more family member seats.';

  @override
  String get commonErrRecordingActive =>
      'The permission can\'t be changed while recording is on.';

  @override
  String get commonErrDocPlan => 'You need a plan to work with this document.';

  @override
  String get coreKitReadMore => 'Read more';

  @override
  String get coreKitReadLess => 'Show less';

  @override
  String coreKitNowAt(String time) {
    return 'now $time';
  }

  @override
  String get coreKitStepDone => 'done';

  @override
  String get coreKitStepCurrent => 'current step';

  @override
  String get coreKitHour => 'Hour';

  @override
  String get coreKitMinute => 'Minute';

  @override
  String get coreKitDay => 'Day';

  @override
  String get coreKitMonth => 'Month';

  @override
  String get coreKitYear => 'Year';

  @override
  String get coreKitMonths =>
      'January,February,March,April,May,June,July,August,September,October,November,December';

  @override
  String devicesAppVersion(String version) {
    return 'App $version';
  }

  @override
  String get devicesRename => 'Rename';

  @override
  String get devicesSignOut => 'Sign out this device';

  @override
  String get devicesSignOutSelf => 'Sign out here';

  @override
  String get devicesSignOutSelfTitle => 'Sign out on this device?';

  @override
  String get devicesNotMe => 'This wasn\'t me';

  @override
  String get devicesNotMeHint =>
      'The device is signed out, then you change your password';

  @override
  String get devicesNotMeTitle => 'Not your device?';

  @override
  String get devicesNotMeText =>
      'The device is signed out of your account right away. Then change your password. That way it can\'t sign in again.';

  @override
  String get devicesNotMeDone => 'Device signed out. Now change your password.';

  @override
  String get devicesNotMeCurrent =>
      'This is the device you\'re using. To leave it, choose “Sign out here”.';

  @override
  String get devicesRenameTitle => 'Device name';

  @override
  String get devicesRenameLead => 'Give the device a name you\'ll recognise.';

  @override
  String get devicesRenameLabel => 'Name';

  @override
  String get devicesRenameHelper =>
      'Leave it empty to go back to the automatic name.';

  @override
  String get devicesPwTitle => 'Change password';

  @override
  String get devicesPwLead =>
      'Enter your current password first, then the new one.';

  @override
  String get devicesPwStepPassword => 'Password';

  @override
  String get devicesPwStepCode => 'Code';

  @override
  String get devicesPwCurrent => 'Current password';

  @override
  String get devicesPwNew => 'New password';

  @override
  String get devicesPwRepeat => 'Repeat the new password';

  @override
  String get devicesPwSignOutOthers => 'Other devices';

  @override
  String get devicesPwSignOutOthersHint => 'They will be signed out';

  @override
  String get devicesPwShow => 'Show password';

  @override
  String get devicesPwHide => 'Hide password';

  @override
  String get devicesPwSame =>
      'The new password must differ from the current one';

  @override
  String get devicesPwCurrentInvalid => 'The current password is wrong';

  @override
  String get devicesPwSave => 'Change password';

  @override
  String get devicesPwDone => 'Password changed';

  @override
  String devicesPwDoneOthers(int count) {
    return 'Password changed. Other devices signed out: $count.';
  }

  @override
  String get devicesStepUpTotp =>
      'Enter the 6-digit code from your Authenticator app.';

  @override
  String devicesStepUpSent(String method) {
    return 'We sent the code via $method. Once you enter it, your password is updated.';
  }

  @override
  String get devicesStepUpSentPlain =>
      'We sent the code. Once you enter it, your password is updated.';

  @override
  String get devicesStepUpInvalid => 'Wrong code. Check it and try again.';

  @override
  String get devicesTypePhone => 'Phone';

  @override
  String get devicesTypeTablet => 'Tablet';

  @override
  String get devicesTypeDesktop => 'Computer';

  @override
  String get devicesActiveNow => 'Active now';

  @override
  String get docFilesPdf => 'PDF';

  @override
  String get docFilesWord => 'Word document';

  @override
  String get docFilesUntitled => 'Document';

  @override
  String get docFilesShare => 'Share';

  @override
  String get docFilesShareFailed => 'Couldn\'t open the share sheet.';

  @override
  String get docFiltersCategory => 'Category';

  @override
  String docFiltersValue(String name, String value) {
    return '$name: $value';
  }

  @override
  String get docRequestsAsk => 'Request a document';

  @override
  String get docRequestsAskTitle => 'Request a document from the client';

  @override
  String docRequestsAskLead(String name) {
    return '$name gets a notice in the app and sends the document as a scan or a file.';
  }

  @override
  String get docRequestsClient => 'Client';

  @override
  String get docRequestsWhich => 'Which document do you need?';

  @override
  String get docRequestsPickType => 'Choose a document';

  @override
  String get docRequestsPresetPassport => 'Passport copy';

  @override
  String get docRequestsPresetLease => 'Lease agreement';

  @override
  String get docRequestsPresetEmployment => 'Employment contract';

  @override
  String get docRequestsPresetCourt => 'Court decision';

  @override
  String get docRequestsPresetOther => 'Other document';

  @override
  String get docRequestsTitleLabel => 'Document title';

  @override
  String get docRequestsTitleHint => 'For example: marriage certificate';

  @override
  String get docRequestsTitleRequired => 'Enter the document title';

  @override
  String get docRequestsNoteLabel => 'Note';

  @override
  String get docRequestsNoteHelper =>
      'Optional. The client sees it with the request.';

  @override
  String get docRequestsNoteHint => 'For example: both sides clearly visible';

  @override
  String get docRequestsAlreadyAsked =>
      'Already requested — the client hasn\'t sent it yet';

  @override
  String get docRequestsAskAgain => 'Request again';

  @override
  String get docRequestsSend => 'Send request';

  @override
  String get docRequestsSent => 'Request sent';

  @override
  String get docRequestsSentLead =>
      'Once the client sends it, this shows “Sent”.';

  @override
  String get docRequestsSectionTitle => 'Client documents';

  @override
  String get docRequestsSectionEmpty =>
      'Ask the client for a passport, contract and other documents here.';

  @override
  String get docRequestsSectionNone => 'None requested yet';

  @override
  String get docRequestsSheetEmptyTitle => 'No documents requested yet';

  @override
  String get docRequestsSheetEmptyText =>
      'Documents you request from the client will appear here.';

  @override
  String docRequestsSummaryWaiting(int count) {
    return '$count waiting';
  }

  @override
  String docRequestsSummarySent(int count) {
    return '$count sent';
  }

  @override
  String get docRequestsAll => 'All';

  @override
  String get docRequestsSellerMenu => 'Documents from clients';

  @override
  String get docRequestsFilterPending => 'Waiting';

  @override
  String get docRequestsFilterSent => 'Sent';

  @override
  String get docRequestsFilterAll => 'All';

  @override
  String get docRequestsNew => 'New request';

  @override
  String get docRequestsPickClient => 'Choose a client';

  @override
  String get docRequestsNoClients =>
      'No clients yet. Ask for documents from an order page';

  @override
  String get docRequestsClientUnavailable =>
      'This client can\'t receive requests';

  @override
  String get docRequestsSellerEmpty =>
      'Documents you request from clients appear here';

  @override
  String get docRequestsSellerEmptyTab => 'Nothing here yet';

  @override
  String get docRequestsWaitingClient => 'Waiting for the client';

  @override
  String get docRequestsStepRequested => 'Requested';

  @override
  String get docRequestsStepSent => 'Sent';

  @override
  String get docRequestsStepWaiting => 'Awaiting';

  @override
  String docRequestsAskedAt(String date) {
    return 'Requested: $date';
  }

  @override
  String docRequestsStatusA11y(String status) {
    return 'Status: $status';
  }

  @override
  String docRequestsFrom(String name) {
    return 'Requested by $name';
  }

  @override
  String get docRequestsFromYourLawyer => 'Requested by your lawyer';

  @override
  String get docRequestsNote => 'Note';

  @override
  String get docRequestsClosed => 'Closed';

  @override
  String get docRequestsMenu => 'Requested documents';

  @override
  String get docRequestsToSend => 'To send';

  @override
  String get docRequestsSentSection => 'Sent';

  @override
  String get docRequestsClosedSection => 'Closed';

  @override
  String get docRequestsEmptyTitle => 'No requested documents';

  @override
  String get docRequestsEmptyText =>
      'When a lawyer asks you for a document, it appears here.';

  @override
  String get docRequestsUnavailable =>
      'This feature isn\'t available right now. Please try later.';

  @override
  String get docRequestsUpload => 'Upload document';

  @override
  String get docRequestsHow => 'How will you send it?';

  @override
  String get docRequestsSourceScan => 'Scan';

  @override
  String get docRequestsSourceScanHint =>
      'Edges are fixed automatically, saved as PDF';

  @override
  String get docRequestsSourceGallery => 'Photo from gallery';

  @override
  String get docRequestsSourceGalleryHint =>
      'A photo of the document you already have';

  @override
  String get docRequestsSourceFiles => 'Choose a file';

  @override
  String docRequestsSourceFilesHint(int mb) {
    return 'PDF, Word or image, up to $mb MB';
  }

  @override
  String get docRequestsPreview => 'Preview';

  @override
  String get docRequestsPickAnother => 'Choose another';

  @override
  String get docRequestsSendFile => 'Send';

  @override
  String get docRequestsSendCheck =>
      'Check the file before sending. A sent file can\'t be withdrawn.';

  @override
  String docRequestsUploading(int percent) {
    return '$percent% uploaded';
  }

  @override
  String get docRequestsUploaded => 'Document sent';

  @override
  String get docRequestsUploadedLead =>
      'The specialist who asked will see it in the app.';

  @override
  String get docRequestsView => 'View';

  @override
  String get docRequestsPhoto => 'Photo';

  @override
  String get docRequestsAttentionOne => 'A document was requested from you';

  @override
  String docRequestsAttentionMany(int count) {
    return '$count documents were requested from you';
  }

  @override
  String docRequestsAttentionOneFrom(String name) {
    return '$name asked you for a document';
  }

  @override
  String docRequestsAttentionManyFrom(String name, int count) {
    return '$name asked you for $count documents';
  }

  @override
  String get docRequestsOpenList => 'View all';

  @override
  String get docRequestsScanPending => 'The file is being security-checked';

  @override
  String get docRequestsFileBlocked => 'The file failed the security check';

  @override
  String get docRequestsOpenFailed => 'Couldn\'t open the file';

  @override
  String get docRequestsErrSellerOnly =>
      'Only verified lawyers can request documents';

  @override
  String docRequestsErrTooMany(int sec) {
    return 'Too many attempts. Try again in ${sec}s';
  }

  @override
  String get docRequestsErrGone =>
      'Request not found. It may have been cancelled';

  @override
  String get docRequestsErrAlreadySent =>
      'A document was already sent for this request';

  @override
  String get docRequestsErrQuota =>
      'The lawyer\'s document storage is full. Try later';

  @override
  String docRequestsErrTooBig(int mb) {
    return 'The file must be $mb MB or smaller';
  }

  @override
  String get docRequestsErrType =>
      'This file type can\'t be sent. Choose a PDF, Word file or image';

  @override
  String get docRequestsErrBroken =>
      'The file can\'t be read. Choose another one';

  @override
  String get docRequestsErrEmpty => 'The file is empty. Choose another one';

  @override
  String get docRequestsErrNoScanner =>
      'No scanner on this phone. Choose a file or photo';

  @override
  String get docRequestsErrScanner => 'Couldn\'t open the scanner';

  @override
  String get docRequestsErrPicker => 'Couldn\'t pick the file';

  @override
  String get docViewerModePages => 'Page';

  @override
  String docViewerModePagesAt(int page, int total) {
    return 'Page · $page/$total';
  }

  @override
  String get docViewerModeReading => 'Read';

  @override
  String get docViewerModeLabel => 'Document view';

  @override
  String docViewerPageCounter(int page, int total) {
    return '$page / $total';
  }

  @override
  String docViewerPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pages',
      one: '$count page',
    );
    return '$_temp0';
  }

  @override
  String docViewerPageOf(int page, int total) {
    return 'Page $page of $total';
  }

  @override
  String get docViewerEmpty => 'The document has no text';

  @override
  String get docViewerPageError => 'Couldn\'t show this page';

  @override
  String get docViewerFileErrorTitle => 'Couldn\'t open the file';

  @override
  String get docViewerFileUnsupported =>
      'This type of file can\'t be shown in the app.';

  @override
  String get docViewerFileEncrypted => 'The file is password-protected.';

  @override
  String get docViewerFileDamaged => 'The file is damaged or incomplete.';

  @override
  String get docViewerFileTooLarge =>
      'The document is too large to show in the app.';

  @override
  String get docViewerFileShareHint =>
      'To open it in another app, tap “Share”.';

  @override
  String get documentsTitle => 'Legal documents';

  @override
  String get documentsMyDocuments => 'My legal documents';

  @override
  String get documentsSearchHint => 'Search: claim, contract…';

  @override
  String get documentsAllLanguages => 'All languages';

  @override
  String documentsTemplatesCount(int n) {
    return '$n templates';
  }

  @override
  String get documentsCatCivil => 'Civil';

  @override
  String get documentsCatEconomic => 'Economic';

  @override
  String get documentsCatAdministrative => 'Administrative';

  @override
  String get documentsCatCriminal => 'Criminal';

  @override
  String get documentsLangUzCyrl => 'Uzbek (Cyrillic)';

  @override
  String get documentsLangUzLatn => 'Uzbek (Latin)';

  @override
  String get documentsLangRu => 'Russian';

  @override
  String get documentsLangEn => 'English';

  @override
  String get documentsFreeView => 'Free to view';

  @override
  String get documentsDocxBadge => 'DOCX';

  @override
  String documentsNoMatch(String q) {
    return 'Nothing found for “$q”';
  }

  @override
  String get documentsNoMatchText =>
      'Try another word or change the direction.';

  @override
  String get documentsEmptyCategory => 'No templates in this direction yet';

  @override
  String get documentsEmptyCategoryText =>
      'Pick another direction or search the whole catalogue.';

  @override
  String get documentsClearSearch => 'Clear search';

  @override
  String get documentsLoadMoreFailed => 'Couldn\'t load. Try again';

  @override
  String get documentsTemplateMissing => 'Template not found';

  @override
  String get documentsTemplateMissingText =>
      'This document was removed or is not available now. Pick another one in the catalogue.';

  @override
  String get documentsPreviewTitle => 'Document sample';

  @override
  String get documentsPreviewError => 'Couldn\'t show the sample';

  @override
  String get documentsResumeTitle => 'You already have work on this document';

  @override
  String get documentsResume => 'Continue';

  @override
  String get documentsHowTitle => 'How shall we prepare it?';

  @override
  String get documentsFill => 'I\'ll fill it in myself';

  @override
  String documentsFillSub(int n) {
    return 'The constructor asks $n questions. The document is built from your answers';
  }

  @override
  String get documentsFillSubNone =>
      'Fill it in the constructor and get the finished file';

  @override
  String get documentsStarting => 'Opening the constructor…';

  @override
  String get documentsLawyer => 'Prepare with the duty lawyer';

  @override
  String get documentsLawyerSub =>
      'No need to pick a lawyer. The first free duty lawyer takes the request';

  @override
  String get documentsDownloadClean => 'Download the clean template';

  @override
  String get documentsDownloading => 'Downloading…';

  @override
  String get documentsFreeNote =>
      'Viewing the sample is free. Downloading and filling it in yourself depend on your plan.';

  @override
  String get documentsPool =>
      'Your request joins the duty lawyers\' queue. The first lawyer to take it does the work, and a chat opens.';

  @override
  String get documentsNeedHint =>
      'For example: a one-year lease, paid monthly…';

  @override
  String get documentsNeedGuide =>
      'Add what the document needs: names, requisites, region, authority.';

  @override
  String get documentsNeedRequired => 'Briefly describe what you need.';

  @override
  String get documentsTypeLabel => 'Document type';

  @override
  String get documentsSending => 'Sending…';

  @override
  String get documentsStartError => 'Couldn\'t open the constructor';

  @override
  String get documentsDownloadError => 'Couldn\'t download the file';

  @override
  String get documentsTabManual => 'Filled in myself';

  @override
  String get documentsTabAi => 'With AI';

  @override
  String get documentsTabLawyer => 'With a lawyer';

  @override
  String get documentsEmpty => 'No documents yet';

  @override
  String get documentsEmptyText =>
      'Once you fill in a document or send a request, they\'ll show up here.';

  @override
  String get documentsBrowse => 'Choose a document';

  @override
  String get documentsDownload => 'Download';

  @override
  String get documentsChatOpen => 'Chat with the lawyer';

  @override
  String get documentsChatNotYet =>
      'Once a lawyer takes the work, you\'ll message them here.';

  @override
  String get documentsChatLoadError =>
      'Couldn\'t open the chat. Please try again.';

  @override
  String get documentsNextFill => 'Check the details and create the document';

  @override
  String get documentsNextLawyer =>
      'Once the advocate prepares it, download it on this page';

  @override
  String get documentsNextDownload => 'Download the finished document';

  @override
  String get documentsNextTrack => 'Track the request status';

  @override
  String get documentsMeetingActive => 'Meeting in progress';

  @override
  String get documentsStepPay => 'Payment';

  @override
  String get documentsStepReview => 'Lawyer review';

  @override
  String get documentsStepReady => 'Ready';

  @override
  String get documentsReadyToast =>
      'Your document is ready. You can download it.';

  @override
  String get documentsStatusQuestionnaire => 'Filling in the details';

  @override
  String get documentsStatusReadyToGenerate => 'Ready to generate';

  @override
  String get documentsStatusAwaitingPayment => 'Waiting for payment';

  @override
  String get documentsStatusPaymentPending => 'Waiting for payment';

  @override
  String get documentsStatusPendingPayment => 'Awaiting payment';

  @override
  String get documentsStatusPaymentRequired => 'Awaiting payment';

  @override
  String get documentsStatusPaymentCancelled => 'Payment cancelled';

  @override
  String get documentsStatusPaymentRejected => 'Payment cancelled';

  @override
  String get documentsStatusLawyerReviewRequested => 'Sent for lawyer review';

  @override
  String get documentsStatusOpenPool => 'Waiting for a lawyer';

  @override
  String get documentsStatusClaimed => 'Lawyer has started';

  @override
  String get documentsStatusLawyerReview => 'Lawyer is reviewing';

  @override
  String get documentsStatusPendingReview => 'Waiting for review';

  @override
  String get documentsStatusInReview => 'Being prepared';

  @override
  String get documentsStatusReview => 'Under review';

  @override
  String get documentsStatusFileReady => 'Document ready';

  @override
  String get documentsStatusRated => 'Rated';

  @override
  String get documentsStatusClosed => 'Closed';

  @override
  String get documentsStatusRejected => 'Rejected';

  @override
  String get documentsStatusCancelled => 'Cancelled';

  @override
  String get documentsNoAccess => 'You don\'t have access to this request.';

  @override
  String get documentsNotFound => 'Request not found.';

  @override
  String get documentsNoFields => 'No extra details needed.';

  @override
  String documentsFilledOf(int done, int total) {
    return '$done/$total completed';
  }

  @override
  String documentsMissingN(int n) {
    return 'Required fields still empty: $n';
  }

  @override
  String get documentsAllFilled => 'All fields completed';

  @override
  String get documentsMissingServer => 'Some required fields are still empty.';

  @override
  String get documentsRequiredField => 'This field is required';

  @override
  String documentsSectionN(int n) {
    return 'Section $n';
  }

  @override
  String get documentsGenerate => 'Generate document';

  @override
  String get documentsSaving => 'Saving…';

  @override
  String get documentsAnswersFailed => 'Answers not saved';

  @override
  String get documentsDocPreview => 'Document preview';

  @override
  String get documentsDateHint => 'dd.mm.yyyy';

  @override
  String get documentsSelectHint => 'Select';

  @override
  String get documentsFree => 'Free';

  @override
  String get documentsPayLead => 'Pay to generate and unlock your document.';

  @override
  String get documentsPay => 'Pay & generate';

  @override
  String get documentsProcessing => 'Processing…';

  @override
  String get documentsCheckStatus => 'Check status';

  @override
  String get documentsBackToAnswers => 'Edit the details';

  @override
  String get documentsPayFailed => 'Payment didn\'t start';

  @override
  String get documentsPayOpen => 'Go to payment page';

  @override
  String get documentsPayUnavailable =>
      'The payment system isn\'t working right now. Please try again a bit later.';

  @override
  String get documentsGeneratingTitle => 'Document is being prepared';

  @override
  String get documentsGeneratingSub =>
      'It opens here once it\'s ready. You can close this page.';

  @override
  String get documentsLawyerReviewSub =>
      'Advocates on duty are reviewing your request. We will tell you the moment one takes it.';

  @override
  String get documentsLawyerReviewStatus => 'Waiting for an advocate on duty';

  @override
  String get documentsClaimedTitle => 'A lawyer took your request';

  @override
  String get documentsClaimedSub =>
      'A lawyer is preparing your document and will contact you if needed. It opens here once it\'s ready.';

  @override
  String get documentsPendingTitle => 'Payment is processing';

  @override
  String get documentsPendingSub =>
      'Your payment is being checked. The document opens here once it\'s ready. You can close this page.';

  @override
  String get documentsStillPending =>
      'The payment isn\'t confirmed yet. Check again shortly.';

  @override
  String get documentsStatusFailed => 'Couldn\'t check the status';

  @override
  String get documentsConstructorContinue => 'Continue in the builder';

  @override
  String get documentsGateTitle => 'Awaiting payment';

  @override
  String get documentsGateSub =>
      'The request hasn\'t gone to the advocates yet. After payment it goes to them automatically.';

  @override
  String get documentsGateStatus => 'Awaiting payment';

  @override
  String get documentsGateNoFacts =>
      'The payment amount is not shown here yet.';

  @override
  String get documentsGatePayMissing =>
      'The payment details didn\'t arrive. Please contact support.';

  @override
  String documentsGatePages(int n) {
    return 'Document: $n pages';
  }

  @override
  String documentsGateIncluded(int n) {
    return 'Free: $n pages';
  }

  @override
  String documentsGateExtra(int n) {
    return 'Extra: $n pages';
  }

  @override
  String get documentsGateRefreshHint =>
      'We tell you when the status changes. You need not wait for that — check it yourself any time.';

  @override
  String get documentsGatePooled =>
      'Payment approved. The request is in the advocates\' queue';

  @override
  String get documentsGatePooledSub =>
      'We\'ll tell you as soon as a duty advocate takes it.';

  @override
  String get documentsCancelledTitle => 'The payment was cancelled';

  @override
  String get documentsCancelledSub =>
      'The request was not sent to the advocates.';

  @override
  String get documentsClosedTitle => 'The request is closed';

  @override
  String get documentsClosedText =>
      'This request was closed or cancelled. If you still need it, pick the document in the catalogue again.';

  @override
  String get documentsReady => 'Your document is ready';

  @override
  String get documentsFileGeneric => 'Generated document';

  @override
  String get documentsOpenFile => 'Open';

  @override
  String get documentsKeptInCabinet =>
      'The document stays in your cabinet. Downloading it again doesn\'t count against the limit.';

  @override
  String get documentsStartNew =>
      'Fill in a new document with different details';

  @override
  String get documentsStaleNotice =>
      'This document may have been generated earlier without any details. Use the button below to fill it in again.';

  @override
  String get documentsFileError => 'Couldn\'t get the file. Try again.';

  @override
  String get documentsPayFirst =>
      'Complete the payment first to get the document.';

  @override
  String get documentsReviewOpen => 'Send for a lawyer\'s review';

  @override
  String get documentsReviewNeedLabel => 'What should they check?';

  @override
  String get documentsReviewNeedDefault => 'Please review the document I built';

  @override
  String get documentsReviewSubmit => 'Send';

  @override
  String get documentsReviewSent =>
      'The document was sent for review. Advocates on duty will look at it.';

  @override
  String get documentsReviewFailed => 'Not sent for a lawyer\'s review';

  @override
  String get documentsLawyerPendingLead =>
      'A request for this document has already gone to an advocate on duty. You cannot send another one until that work is finished.';

  @override
  String get documentsMeetingStarted =>
      'Your lawyer started a meeting. Answer the call.';

  @override
  String get documentsMyDocumentsSub => 'Request status and ready files';

  @override
  String get documentsCatalogLanguage => 'Document language';

  @override
  String get documentsCatalogSearchShort => 'Search documents';

  @override
  String get documentsFlowCase => 'CASE';

  @override
  String get documentsFlowLawyer => 'Lawyer';

  @override
  String get documentsFlowAssigning => 'Being assigned';

  @override
  String get documentsFlowStepAnswers => 'Answers';

  @override
  String get documentsFlowStepRequest => 'Request';

  @override
  String get documentsFlowStepWork => 'In progress';

  @override
  String documentsFlowStepN(int n) {
    return 'Step $n of 4';
  }

  @override
  String get documentsFlowContinue => 'Continue filling in';

  @override
  String get documentsFlowPay => 'Go to payment';

  @override
  String get documentsFlowGateShort => 'Goes to the advocates after payment';

  @override
  String get documentsFlowPendingShort =>
      'The document is prepared once confirmed';

  @override
  String get documentsFlowGeneratingShort =>
      'It opens here as soon as it is ready';

  @override
  String get documentsFlowLawyerWaitShort =>
      'The first free lawyer takes the work';

  @override
  String get documentsFlowClaimedShort =>
      'The lawyer is preparing your document';

  @override
  String get documentsFlowClosedShort =>
      'If needed, pick the document again in the catalog';

  @override
  String get documentsFlowEmptyMode => 'No documents of this type yet';

  @override
  String get documentsFlowEmptyModeText =>
      'Pick another type or prepare a new document from the catalog.';

  @override
  String get documentsFlowFilterLabel => 'How it is prepared';

  @override
  String documentsFlowReadyAt(String date) {
    return 'Ready · $date';
  }

  @override
  String get documentsRequestTitle => 'Document';

  @override
  String documentsRequestCreatedAt(String date) {
    return 'Created: $date';
  }

  @override
  String documentsRequestFilled(int percent) {
    return '$percent% filled in';
  }

  @override
  String documentsRequestLeft(int n) {
    return '$n required fields left';
  }

  @override
  String get documentsRequestPlanTitle =>
      'A plan is needed to create the document';

  @override
  String get documentsRequestPlanText =>
      'With the Personal Lawyer plan you fill in the document yourself and get the ready file.';

  @override
  String get documentsRequestPlanAction => 'Choose a plan';

  @override
  String get documentsRequestGateRow => 'Lawyer review fee';

  @override
  String get documentsDoneView => 'View document';

  @override
  String get documentsDateDay => 'Day';

  @override
  String get documentsDateMonth => 'Month';

  @override
  String get documentsDateYear => 'Year';

  @override
  String get documentsDateMonths =>
      'January,February,March,April,May,June,July,August,September,October,November,December';

  @override
  String get documentsCategoriesTitle => 'Categories';

  @override
  String documentsQuestionsN(int n) {
    return '$n questions';
  }

  @override
  String get documentsPreviewExpand => 'Show full text';

  @override
  String get documentsShare => 'Share';

  @override
  String get documentsShareFailed => 'Couldn\'t open the share sheet.';

  @override
  String get documentsReviewOpenSub =>
      'A duty lawyer will review your document';

  @override
  String get documentsViewerOpen => 'View the document';

  @override
  String documentsViewerCaption(String pages) {
    return 'Full sample · $pages · free';
  }

  @override
  String get documentsViewerCaptionShort => 'Full sample · free';

  @override
  String get documentsViewerSample => 'Sample';

  @override
  String get documentsViewerStartFill => 'Start filling in';

  @override
  String get documentsTemplateRecommended => 'Recommended';

  @override
  String get documentsTemplateCleanSub => 'Word (DOCX) · with a plan';

  @override
  String get documentsTemplatePlanNeeded => 'Plan required';

  @override
  String get documentsLawyerSend => 'Send';

  @override
  String get documentsLawyerNeedLabel => 'What you need';

  @override
  String get documentsLawyerAlreadySent =>
      'A request for this document has already been sent. Track it in “My legal documents”.';

  @override
  String get documentsGatePlanAction => 'Choose a plan';

  @override
  String get documentsGatePlanTitle => 'Preparing documents needs a plan';

  @override
  String get documentsGatePlanText =>
      'With the Personal Lawyer plan you fill in documents in the builder and get the finished file. Viewing a document is free.';

  @override
  String get documentsGatePlanFillTitle =>
      'Filling in a document yourself needs a plan';

  @override
  String get documentsGatePlanFillText =>
      'With the Personal Lawyer plan you fill in the document in the builder yourself and get the finished file. Viewing it is free.';

  @override
  String get documentsGatePlanLawyerTitle =>
      'Preparing with a lawyer needs a plan';

  @override
  String get documentsGatePlanLawyerText =>
      'With the Personal Lawyer plan you send the request to the duty lawyer, who prepares the document for you. Viewing it is free.';

  @override
  String get documentsGatePlanCleanTitle =>
      'Downloading the template needs a plan';

  @override
  String get documentsGatePlanCleanText =>
      'With the Personal Lawyer plan you download the clean Word template and fill it in yourself. Viewing it is free.';

  @override
  String get documentsGatePlanAnswersTitle =>
      'Saving your answers needs a plan';

  @override
  String get documentsGatePlanAnswersText =>
      'With the Personal Lawyer plan your answers are saved and the document is built from them.';

  @override
  String get documentsGatePlanPaymentTitle =>
      'Getting the document needs a plan';

  @override
  String get documentsGatePlanPaymentText =>
      'With the Personal Lawyer plan you create and download the finished document.';

  @override
  String get documentsGatePlanFileTitle => 'Getting the file needs a plan';

  @override
  String get documentsGatePlanFileText =>
      'With the Personal Lawyer plan you download the finished document file.';

  @override
  String get documentsGatePlanLimitTitle => 'Your plan\'s limit is used up';

  @override
  String get documentsGatePlanLimitText =>
      'Your plan\'s document limit is used up. Choose a bigger plan or wait for the limit to renew.';

  @override
  String get homeTitle => 'Home';

  @override
  String get homeAiSend => 'Get an answer';

  @override
  String get homeAiOpen => 'Full AI chat';

  @override
  String get homeServicesTitle => 'Services';

  @override
  String get homeServicesSub =>
      'Services with a known price and a clear result';

  @override
  String get homeAllDayHint => 'Around the clock, 24/7';

  @override
  String get homeSvcDocsTitle => 'Legal documents';

  @override
  String get homeSvcDocsSub => 'Applications, contracts, claims';

  @override
  String get homeSvcLawyersTitle => 'Advocates & lawyers';

  @override
  String get homeSvcLawyersSub =>
      'Advocates\' and lawyers\' services, with prices';

  @override
  String get homeSvcAiTitle => 'Artificial intelligence';

  @override
  String get homeSvcAiSub => 'Instant answers grounded in the law';

  @override
  String get homeSvcTrafficTitle => 'Legal consultation on a road accident';

  @override
  String get homeSvcTrafficSub => 'Accidents, insurance and damages';

  @override
  String get homeSvcOrdersTitle => 'My service orders';

  @override
  String get homeSvcPlansTitle => 'Plans';

  @override
  String get homeAreasTitle => 'Choose the area of your problem or issue';

  @override
  String get homeAreasSub =>
      'Which area is your problem in? Pick one and we\'ll show matching services and specialists.';

  @override
  String get homeAreasAll => 'All areas';

  @override
  String get homeSearchHint => 'Search for an advocate, lawyer or service';

  @override
  String get homeRegion => 'Region';

  @override
  String get homeSearch => 'Search';

  @override
  String get homeWorksTitle => 'Cases in progress';

  @override
  String get homeWorksAll => 'View all';

  @override
  String homeWorksStep(int n) {
    return '$n/4';
  }

  @override
  String get homeWorksChat => 'Open chat';

  @override
  String get homeWorksEmpty => 'No cases in progress yet';

  @override
  String get homeWorksEmptyText =>
      'Once you order a service, your cases will appear here.';

  @override
  String get homeWorksEmptyCta => 'Find a specialist';

  @override
  String get homeWorksCase => 'CASE';

  @override
  String get homeWorksSpecialist => 'Specialist';

  @override
  String get homeWorksAssigning => 'Being assigned';

  @override
  String get homeTrackRequest => 'Request';

  @override
  String get homeTrackPayment => 'Payment';

  @override
  String get homeTrackWork => 'In progress';

  @override
  String get homeTrackDone => 'Result';

  @override
  String get homeStageRequest => 'Request received';

  @override
  String get homeStageMatching => 'Choosing a specialist';

  @override
  String get homeStagePayment => 'Starts after payment';

  @override
  String get homeStageWork => 'Specialist at work';

  @override
  String get homeStageDone => 'Result ready';

  @override
  String get homeReferralTitle => 'Refer a friend';

  @override
  String get homeReferralText =>
      'A bonus for every friend. If 5 or more friends subscribe, get up to 5% off your subscription.';

  @override
  String homeReferralJoined(int n) {
    return 'Referrals: $n joined';
  }

  @override
  String get homeAreaLaborSub => 'Dismissal, salary';

  @override
  String get homeAreaFamilySub => 'Marriage, alimony, guardianship';

  @override
  String get homeAreaPropertySub => 'Lease, purchase and sale';

  @override
  String get homeAreaTrafficSub => 'Insurance, damages';

  @override
  String get homeAreaBusinessSub => 'Company, contracts, tax';

  @override
  String get homeAreaInheritanceSub => 'Wills, registering an estate';

  @override
  String get homeAreaCriminalSub => 'Defense, investigation';

  @override
  String get homeAreaConsumerSub => 'Returns, services';

  @override
  String get homeAreaCyberSub => 'Card theft, online scams';

  @override
  String get homeAreaDebtSub => 'IOUs, unpaid loans';

  @override
  String get homeOrderStatusNew => 'New';

  @override
  String get homeOrderStatusWaitingInfo => 'Waiting for details';

  @override
  String get homeOrderStatusWaitingDocs => 'Waiting for documents';

  @override
  String get homeOrderStatusWaitingPayment => 'Awaiting payment';

  @override
  String get homeOrderStatusFullPaymentRequired => 'Awaiting full payment';

  @override
  String get homeOrderStatusPending => 'Awaiting the specialist';

  @override
  String get homeOrderStatusCancellationReview => 'Cancellation under review';

  @override
  String get homeOrderStatusSellerSelection => 'Choosing a performer';

  @override
  String get homeOrderStatusSentToSeller => 'Sent to the performer';

  @override
  String get homeOrderStatusPaid => 'Paid';

  @override
  String get homeOrderStatusAccepted => 'Accepted';

  @override
  String get homeOrderStatusStarted => 'Work started';

  @override
  String get homeOrderStatusInProgress => 'In progress';

  @override
  String get homeOrderStatusResultReady => 'Result ready';

  @override
  String get homeOrderStatusQualityCheck => 'Quality check';

  @override
  String get homeOrderStatusDelivered => 'Delivered';

  @override
  String get homeOrderStatusClientConfirmation =>
      'Waiting for your confirmation';

  @override
  String get homeOrderStatusResolutionRequired => 'Awaiting a decision';

  @override
  String get homeOrderStatusRefundPending => 'Refund in progress';

  @override
  String get homeOrderStatusReassigned => 'Passed to another specialist';

  @override
  String get homeCatBiznesOchishVaKompaniya => 'Starting a business';

  @override
  String get homeCatBrendIntellektualMulkVaInternet =>
      'Brands, IP and the internet';

  @override
  String get homeCatDavlatOrganlariBilanNizolar => 'Disputes with state bodies';

  @override
  String get homeCatHujjatVaArizalar => 'Documents and applications';

  @override
  String get homeCatIqtisodBiznesVaQardorilikaOidIshlar =>
      'Economy, business and debt';

  @override
  String get homeCatJinoyatIshlari => 'Criminal cases';

  @override
  String get homeCatLegalDocAdministrative => 'Administrative';

  @override
  String get homeCatLegalDocCriminal => 'Criminal';

  @override
  String get homeCatMamuriyIshlar => 'Administrative cases';

  @override
  String get homeCatMehnatQonunchiligi => 'Employment law';

  @override
  String get homeCatMeros => 'Inheritance';

  @override
  String get homeCatOilaVaNikoh => 'Family and marriage';

  @override
  String get homeCatQarzPulVaUndirish => 'Debts, money and recovery';

  @override
  String get homeCatShartnomalar => 'Contracts';

  @override
  String get homeCatSoliqVaBojxona => 'Tax and customs';

  @override
  String get homeCatSudVaNizolar => 'Courts and disputes';

  @override
  String get homeCatTadbirkorlikVaBiznesHimoyasi => 'Business protection';

  @override
  String get homeCatUyJoyVaKochmasMulk => 'Housing and real estate';

  @override
  String get homeCatXorijVizaVaMigratsiya => 'Abroad, visas and migration';

  @override
  String get homeCatZararVaIstemolchiHuquqlari => 'Damages and consumer rights';

  @override
  String get homeLegalBusiness => 'Business & tax';

  @override
  String get homeLegalConsumer => 'Consumer rights';

  @override
  String get homeLegalCyber => 'Cyberattack';

  @override
  String get homeLegalDebt => 'Debt recovery';

  @override
  String get homeLegalCriminal => 'Criminal cases';

  @override
  String get homeLegalFamily => 'Family law';

  @override
  String get homeLegalInheritance => 'Inheritance';

  @override
  String get homeLegalLabor => 'Labor law';

  @override
  String get homeLegalProperty => 'Real estate';

  @override
  String get homeLegalTraffic => 'Road accidents';

  @override
  String get homeRegionAndijan => 'Andijan';

  @override
  String get homeRegionBukhara => 'Bukhara';

  @override
  String get homeRegionFergana => 'Fergana';

  @override
  String get homeRegionJizzakh => 'Jizzakh';

  @override
  String get homeRegionKashkadarya => 'Kashkadarya';

  @override
  String get homeRegionKhorezm => 'Khorezm';

  @override
  String get homeRegionNamangan => 'Namangan';

  @override
  String get homeRegionNavoi => 'Navoi';

  @override
  String get homeRegionSamarkand => 'Samarkand';

  @override
  String get homeRegionTashkent => 'Tashkent city';

  @override
  String get homeRegionKarakalpakstan => 'Republic of Karakalpakstan';

  @override
  String get homeRegionSyrdarya => 'Syrdarya';

  @override
  String get homeRegionSurkhandarya => 'Surkhandarya';

  @override
  String get homeRegionTashkentRegion => 'Tashkent region';

  @override
  String get homeRoleAdvokat => 'Advocate';

  @override
  String get homeRoleOrganization => 'Law firm';

  @override
  String get homeRoleYurist => 'Lawyer';

  @override
  String get homeSpecAdministrative => 'Administrative cases';

  @override
  String get homeSpecCivil => 'Civil cases';

  @override
  String get homeSpecCriminal => 'Criminal cases';

  @override
  String get homeSpecEconomic => 'Economic cases';

  @override
  String get homeSpecFamily => 'Family cases';

  @override
  String get homeSpecIp => 'Intellectual property';

  @override
  String get homeSpecLabor => 'Labor disputes';

  @override
  String get homeSpecMigration => 'Migration & citizenship';

  @override
  String get homeSpecRealEstate => 'Real estate';

  @override
  String get homeSpecTax => 'Tax disputes';

  @override
  String get homeQuickLawyers => 'Specialists';

  @override
  String get homeQuickOrders => 'Orders';

  @override
  String get homeAiHints =>
      'Describe your situation in plain words — Tezkor Himoya understands it and points you to a solution\nDescribe your situation in plain words — Tezkor Himoya understands it\nDescribe your situation in plain words\nDescribe your situation…\nWhat happened?';

  @override
  String get homeSeeAll => 'See all';

  @override
  String get homeBannersLabel => 'Banners';

  @override
  String get homeBannerLawyers => 'Find trusted advocates and lawyers';

  @override
  String get homeBannerAi => 'AI assistant grounded in the law';

  @override
  String get homeBannerDocs => 'Browse any document for free';

  @override
  String get homeServiceUrgent => 'Duty lawyer';

  @override
  String get homeServiceDocs => 'Prepare a document';

  @override
  String get homeServiceAll => 'Services';

  @override
  String get homeServicePlans => 'Personal lawyer plans';

  @override
  String get homeServiceSos => 'Emergency help';

  @override
  String get homeBadgeNew => 'new';

  @override
  String get homeBadge247 => '24/7';

  @override
  String get homeTourTitle => 'Let me briefly tell you about this app';

  @override
  String get homeTourText =>
      'Ask a question, pick a service or call the lawyer on duty in a couple of taps.';

  @override
  String get homeTourStart => 'Show me';

  @override
  String get homeTourAiText =>
      'Write your problem or question to the Tezkor Himoya AI — it gives a professional answer based on the laws of Uzbekistan and, if needed, finds the right type of legal service and specialist (advocate or lawyer) for you.';

  @override
  String get homeTourServicesText =>
      'Services — here you can easily find about 200 standardized legal and advocacy services for your problem, with quality monitored by Tezkor Himoya, see the prices in advance, choose and pay.';

  @override
  String get homeTourTrafficText =>
      'Road accidents — if you get into a road traffic accident, you can reach the duty lawyer from here right away: they will explain what to do at the scene and which documents need to be drawn up, and protect your rights.';

  @override
  String get homeTourUrgentText =>
      'The duty lawyer section works 24/7: get legal help remotely at any time — talk to a lawyer by video or audio, write in chat or get a second opinion.';

  @override
  String get homeTourSosText =>
      'Emergency help (SOS) — if you are detained, called in by the police, searched or in court, one tap connects you to the duty lawyer. Available with the Personal Lawyer plan.';

  @override
  String get homeTourNext => 'Next';

  @override
  String get homeTourDone => 'Got it';

  @override
  String get homeTourLater => 'Maybe later';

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
  String get langBadgeOld => 'old';

  @override
  String get langBadgeNew => 'new';

  @override
  String get langHintUz => 'Current Latin script';

  @override
  String langHintUzLatn(String letters) {
    return 'New Latin alphabet: $letters';
  }

  @override
  String get langHintUzCyrl => 'Cyrillic script';

  @override
  String get launchQuickAi => 'Ask AI';

  @override
  String get launchQuickAiSub => 'Describe your situation';

  @override
  String get launchQuickSos => 'Emergency help';

  @override
  String get launchQuickSosSub => 'Duty lawyer 24/7';

  @override
  String get launchQuickOrders => 'My applications';

  @override
  String get launchQuickChats => 'Messages';

  @override
  String get launchQuickRequests => 'Orders';

  @override
  String get launchQuickCases => 'My cases';

  @override
  String get launchQuickProfile => 'Profile';

  @override
  String get launchQuickOnboarding => 'Get verified';

  @override
  String get lawyerAiHints =>
      'Ask about a case or the law and TH AI will help\nAsk about a case or the law\nAsk TH AI a question\nAsk a question…';

  @override
  String get lawyerAiOpen => 'Open TH AI';

  @override
  String get lawyerAiStop => 'Stop';

  @override
  String get lawyerAiTitle => 'TH AI';

  @override
  String get lawyerAiTagline => 'Assistant for your cases and clients';

  @override
  String get lawyerAiThinking => 'Preparing an answer…';

  @override
  String get lawyerAiElapsed => 'Elapsed';

  @override
  String get lawyerAiNewChat => 'New chat';

  @override
  String get lawyerAiIntroTitle => 'Where shall we start today?';

  @override
  String get lawyerAiIntroText =>
      'I prepare analysis and drafts for your cases, deadlines and client requests.';

  @override
  String get lawyerAiSuggest => 'Suggested questions';

  @override
  String get lawyerAiPromptPrioritize => 'Prioritize my work';

  @override
  String get lawyerAiPromptDeadlines => 'Show my upcoming deadlines';

  @override
  String get lawyerAiDisclaimer =>
      'TH AI answers are not a final legal decision';

  @override
  String get lawyerAiLimited => 'Limited mode: the answer may be simplified.';

  @override
  String get lawyerAiPartial => 'Some data could not be loaded.';

  @override
  String get lawyerAiEmptyAnswer => 'TH AI returned no text answer.';

  @override
  String lawyerAiOpenTo(String title) {
    return 'Open: $title';
  }

  @override
  String get lawyerAiBasedOn => 'Based on:';

  @override
  String get lawyerAiDraft => 'Draft';

  @override
  String get lawyerAiShowAll => 'Show all';

  @override
  String get lawyerAiShowLess => 'Show less';

  @override
  String get lawyerAiNotSent => 'No answer received';

  @override
  String get lawyerAiStopped =>
      'Request stopped. Your question is kept, and you can send it again.';

  @override
  String get lawyerAiErrTimeout =>
      'The answer took too long. Please try again shortly.';

  @override
  String get lawyerAiErrRate => 'Too many requests. Please try again shortly.';

  @override
  String get lawyerAiErrFailed =>
      'TH AI couldn\'t answer right now. Please try again shortly.';

  @override
  String get lawyerAiErrMode =>
      'TH AI isn\'t set up yet. Please write to support.';

  @override
  String get lawyerAiErrOther => 'The request failed. Please try again.';

  @override
  String get lawyerAiWriteSupport => 'Write to support';

  @override
  String get lawyerAiQuotaTitle => 'Monthly limit reached';

  @override
  String lawyerAiQuotaText(int used, int limit) {
    return 'Your TH AI request limit is used up ($used / $limit). Choose a plan to continue.';
  }

  @override
  String get lawyerAiQuotaTextShort =>
      'Your TH AI request limit is used up. Choose a plan to continue.';

  @override
  String get lawyerAiChoosePlan => 'Choose a plan';

  @override
  String get lawyerAiUnavailableTitle => 'TH AI isn\'t available yet';

  @override
  String get lawyerAiUnavailableText =>
      'This assistant isn\'t enabled for your account. If you have questions, write to support.';

  @override
  String get lawyerAiCtxOrder => 'Order';

  @override
  String get lawyerAiCtxCase => 'Case';

  @override
  String get lawyerAiCtxDocument => 'Document request';

  @override
  String get lawyerAiCtxChat => 'Client chat';

  @override
  String get lawyerAiCtxMeeting => 'Meeting';

  @override
  String get lawyerAiCtxChecklist => 'Checklist';

  @override
  String get lawyerAiCtxEditor => 'Document editor';

  @override
  String get lawyerAiCtxQueue => 'Order queue';

  @override
  String lawyerAiCtxLabel(String type, String title) {
    return '$type · $title';
  }

  @override
  String get lawyerAiCtxDetached => 'Context detached, general questions';

  @override
  String get lawyerAiDetach => 'Detach context';

  @override
  String get lawyerAiAttach => 'Restore context';

  @override
  String get lawyerAiMenu => 'More';

  @override
  String get lawyerAiPromptSummarizeRequest => 'Summarize the client request';

  @override
  String get lawyerAiPromptMissingFacts => 'Find missing facts and evidence';

  @override
  String get lawyerAiPromptWorkPlan => 'Create a work plan';

  @override
  String get lawyerAiPromptFactTimeline => 'Build a fact timeline';

  @override
  String get lawyerAiPromptEvidenceMap => 'Map facts to evidence';

  @override
  String get lawyerAiPromptContradictions => 'Find contradictions and risks';

  @override
  String get lawyerAiPromptReviewDraft => 'Review the document draft';

  @override
  String get lawyerAiPromptClientReply => 'Draft a client reply';

  @override
  String get lawyerAiPromptMeetingAgenda => 'Prepare the meeting agenda';

  @override
  String get lawyerAiPromptMeetingSummary => 'Summarize the meeting';

  @override
  String get lawyerAiPromptScopeReview => 'Review scope and additional work';

  @override
  String get lawyerAiPromptCompletionCheck => 'Check completion readiness';

  @override
  String get lawyerAiPromptHandoffPack => 'Prepare a handoff pack';

  @override
  String get lawyerAiActionUntitled => 'AI draft';

  @override
  String get lawyerAiActionPreview => 'AI suggestion';

  @override
  String get lawyerAiActionTypeSaveDraft => 'Draft';

  @override
  String get lawyerAiActionTypeSaveNote => 'Note';

  @override
  String get lawyerAiActionTypeSaveWorkPlan => 'Work plan';

  @override
  String get lawyerAiActionTypeSaveTimeline => 'Timeline';

  @override
  String get lawyerAiActionTypeSaveEvidenceMap => 'Evidence map';

  @override
  String get lawyerAiActionTypeSaveMeetingSummary => 'Meeting summary';

  @override
  String get lawyerAiActionTypeDraftClientReply => 'Client reply draft';

  @override
  String get lawyerAiActionTypeDraftComplaint => 'Complaint draft';

  @override
  String get lawyerAiActionTypeDraftDocument => 'Document draft';

  @override
  String get lawyerAiActionTypeCreateHandoff => 'Handoff pack';

  @override
  String lawyerAiActionRelated(String title) {
    return 'Related: $title';
  }

  @override
  String get lawyerAiActionManual =>
      'The AI does not perform this action. Do it in the relevant section.';

  @override
  String get lawyerAiActionSave => 'Save as draft';

  @override
  String get lawyerAiActionSaving => 'Saving…';

  @override
  String get lawyerAiActionSaved => 'Draft saved';

  @override
  String get lawyerAiActionViewDrafts => 'View drafts';

  @override
  String get lawyerAiActionNotExecuted =>
      'Not executed. The AI can\'t perform this action. Do it yourself in the relevant section.';

  @override
  String get lawyerAiActionConfirmRequired =>
      'Confirmation is required to save.';

  @override
  String get lawyerAiActionConfirm => 'Confirm';

  @override
  String get lawyerAiActionConfirmTitle => 'Confirm saving the draft';

  @override
  String get lawyerAiActionConfirmText =>
      'This text will only be saved as a draft. Nothing will be sent, paid or executed.';

  @override
  String get lawyerAiActionError =>
      'The draft was not saved. Please try again.';

  @override
  String get lawyerAiErrNotFound =>
      'The selected work was not found or you have no access. Detach the context and try again.';

  @override
  String get lawyerAiErrContent => 'There is no text to save.';

  @override
  String get lawyerAiAiMade => 'Prepared by AI';

  @override
  String get lawyerAiRate => 'Rate';

  @override
  String lawyerAiRated(int rating) {
    return 'Your rating: $rating/5';
  }

  @override
  String get lawyerAiFeedbackTitle => 'How was this answer?';

  @override
  String get lawyerAiFeedbackLead => 'Your rating helps improve TH AI answers.';

  @override
  String lawyerAiFeedbackStar(int n) {
    return '$n of 5';
  }

  @override
  String get lawyerAiFeedbackUseful => 'The answer was helpful';

  @override
  String get lawyerAiFeedbackComment => 'Comment (optional, no personal data)';

  @override
  String get lawyerAiFeedbackSend => 'Send';

  @override
  String get lawyerAiFeedbackSent => 'Thank you! Feedback sent.';

  @override
  String get lawyerAiFeedbackError => 'Rating was not sent. Please try again.';

  @override
  String get lawyerAiFeedbackPick => 'Choose a rating';

  @override
  String get lawyerAiDrafts => 'Drafts';

  @override
  String lawyerAiDraftsFor(String title) {
    return 'Drafts for $title';
  }

  @override
  String get lawyerAiDraftsAll => 'All your AI drafts';

  @override
  String get lawyerAiDraftsEmptyCtx => 'No drafts for this work';

  @override
  String get lawyerAiDraftsEmpty => 'No drafts yet';

  @override
  String get lawyerAiDraftsEmptyHint =>
      'Drafts suggested by the AI can be saved from the chat after you confirm.';

  @override
  String get lawyerAiDraftsUntitled => 'Untitled draft';

  @override
  String get lawyerAiDraftStatusDraft => 'Draft';

  @override
  String get lawyerAiDraftStatusSaved => 'Saved';

  @override
  String get lawyerAiDraftStatusCompleted => 'Completed';

  @override
  String get lawyerAiDraftStatusArchived => 'Archived';

  @override
  String get lawyerAiDraftStatusDeleted => 'Deleted';

  @override
  String get lawyerAiShare => 'Share';

  @override
  String get lawyerAiTextTitle => 'Analyze a text';

  @override
  String get lawyerAiTextCard =>
      'Paste case materials or a document. TH AI will analyze it';

  @override
  String get lawyerAiTextLead =>
      'Paste the case facts or a document and pick the type of analysis.';

  @override
  String get lawyerAiTextLabel => 'Case materials or question';

  @override
  String lawyerAiTextMin(int n) {
    return 'Type at least $n characters';
  }

  @override
  String get lawyerAiTextTools => 'Analysis type';

  @override
  String get lawyerAiTextAsk => 'Send as a question';

  @override
  String get lawyerAiTextRun => 'Analyze';

  @override
  String get lawyerAiTextFree => 'Free question';

  @override
  String get lawyerAiTextFreeNote => 'TH AI answers your text as a question';

  @override
  String get lawyerAiTextAnswer => 'Answer';

  @override
  String get lawyerAiTextPrivacy =>
      'Privacy: phone numbers, email addresses, PINFL and passport numbers are masked before they are sent to the AI.';

  @override
  String get lawyerAiToolSummarize => 'Summary';

  @override
  String get lawyerAiToolChronology => 'Chronology';

  @override
  String get lawyerAiToolCompare => 'Comparison';

  @override
  String get lawyerAiToolContradictions => 'Contradictions';

  @override
  String get lawyerAiToolMissing => 'Missing documents';

  @override
  String get lawyerAiToolDeadlines => 'Deadlines';

  @override
  String get lawyerAiToolQuestions => 'Questions';

  @override
  String get lawyerAiToolDraft => 'Draft reply';

  @override
  String get lawyerAiPageTitle => 'Artificial intelligence';

  @override
  String get lawyerAiPlans => 'TH AI plans';

  @override
  String get lawyerAiRecentDrafts => 'Recent drafts';

  @override
  String get lawyerAiSeeAll => 'See all';

  @override
  String lawyerAiTrialPill(int n) {
    return '$n d';
  }

  @override
  String get lawyerAiTrialPillToday => 'today';

  @override
  String get lawyerAssistDisclaimer =>
      'AI draft, not legal advice. Check it before sending.';

  @override
  String get lawyerAssistToolsTitle => 'Lawyer tools';

  @override
  String get lawyerAssistReplyTitle => 'AI reply';

  @override
  String get lawyerAssistReplyLead =>
      'Pick a goal. TH AI drafts three replies, and the one you choose goes into the message field.';

  @override
  String get lawyerAssistIntent => 'Goal';

  @override
  String get lawyerAssistIntentAuto => 'From the conversation';

  @override
  String get lawyerAssistIntentGreeting => 'Greeting';

  @override
  String get lawyerAssistIntentFirstContact => 'First contact';

  @override
  String get lawyerAssistIntentRequestDocuments => 'Ask for documents';

  @override
  String get lawyerAssistIntentFeeQuote => 'Quote the fee';

  @override
  String get lawyerAssistIntentPaymentReminder => 'Payment reminder';

  @override
  String get lawyerAssistIntentStatusUpdate => 'Status update';

  @override
  String get lawyerAssistIntentDeadlineReminder => 'Deadline reminder';

  @override
  String get lawyerAssistIntentFollowUp => 'Follow-up';

  @override
  String get lawyerAssistIntentMeetingSchedule => 'Schedule a meeting';

  @override
  String get lawyerAssistIntentDecline => 'Polite decline';

  @override
  String get lawyerAssistIntentExplainLawBasics => 'Explain the process';

  @override
  String get lawyerAssistIntentClosing => 'Closing the matter';

  @override
  String get lawyerAssistIntentConfidentiality => 'Confidentiality';

  @override
  String get lawyerAssistTone => 'Tone';

  @override
  String get lawyerAssistToneFormal => 'Formal';

  @override
  String get lawyerAssistToneFriendly => 'Friendly';

  @override
  String get lawyerAssistLanguage => 'Reply language';

  @override
  String get lawyerAssistLangUz => 'Uzbek';

  @override
  String get lawyerAssistLangRu => 'Russian';

  @override
  String get lawyerAssistLangEn => 'English';

  @override
  String get lawyerAssistLangAuto => 'Automatic';

  @override
  String get lawyerAssistInstruction => 'Extra instruction';

  @override
  String get lawyerAssistInstructionHint =>
      'For example: suggest meeting on Thursday';

  @override
  String get lawyerAssistGet => 'Get replies';

  @override
  String get lawyerAssistAgain => 'Other replies';

  @override
  String get lawyerAssistWorking => 'TH AI is drafting…';

  @override
  String lawyerAssistVariant(int n) {
    return 'Option $n';
  }

  @override
  String get lawyerAssistUseText => 'Put into the message field';

  @override
  String lawyerAssistFillIn(String names) {
    return 'Fill in: $names';
  }

  @override
  String get lawyerAssistRisk => 'Check';

  @override
  String get lawyerAssistFromTemplate => 'Pick a template';

  @override
  String get lawyerAssistFromTemplateNote =>
      'Ready texts: greeting, payment, documents and more';

  @override
  String lawyerAssistRateLimited(int minutes) {
    return 'The hourly limit is used up. Try again in $minutes min.';
  }

  @override
  String get lawyerAssistPaused =>
      'TH AI is paused for now. Try again a bit later.';

  @override
  String get lawyerAssistTemplatesTitle => 'Reply templates';

  @override
  String get lawyerAssistTemplatesSearch => 'Template name or text';

  @override
  String get lawyerAssistTemplatesEmpty => 'No templates found';

  @override
  String get lawyerAssistTemplatesEmptyText => 'Try another section or word.';

  @override
  String get lawyerAssistTemplatesNew => 'New template';

  @override
  String get lawyerAssistTemplatesMine => 'My templates';

  @override
  String get lawyerAssistCatFirstContact => 'First contact';

  @override
  String get lawyerAssistCatDocuments => 'Documents';

  @override
  String get lawyerAssistCatFeePayment => 'Fees and payment';

  @override
  String get lawyerAssistCatReminders => 'Reminders';

  @override
  String get lawyerAssistCatStatus => 'Case status';

  @override
  String get lawyerAssistCatClosing => 'Closing';

  @override
  String get lawyerAssistCatDifficult => 'Difficult cases';

  @override
  String get lawyerAssistCatConfidentiality => 'Confidentiality';

  @override
  String get lawyerAssistCatCustom => 'Other';

  @override
  String get lawyerAssistVarClientName => 'Client name';

  @override
  String get lawyerAssistVarLawyerName => 'Lawyer name';

  @override
  String get lawyerAssistVarOrderTitle => 'Order title';

  @override
  String get lawyerAssistVarCaseNumber => 'Case number';

  @override
  String get lawyerAssistVarDeadline => 'Deadline';

  @override
  String get lawyerAssistVarHearingDate => 'Hearing date';

  @override
  String get lawyerAssistVarAmount => 'Amount';

  @override
  String get lawyerAssistVarDocumentList => 'Document list';

  @override
  String get lawyerAssistVarMeetingTime => 'Meeting time';

  @override
  String get lawyerAssistVarMeetingPlace => 'Meeting place';

  @override
  String get lawyerAssistVarNextStep => 'Next step';

  @override
  String get lawyerAssistVarContactPhone => 'Contact phone';

  @override
  String get lawyerAssistTemplateValues => 'Values';

  @override
  String get lawyerAssistTemplateValuesNote =>
      'Empty fields are taken from the client or order details.';

  @override
  String get lawyerAssistTemplatePrepare => 'Prepare the text';

  @override
  String get lawyerAssistTemplateReady => 'Ready text';

  @override
  String get lawyerAssistTemplateText => 'Template text';

  @override
  String get lawyerAssistTemplateEditTitle => 'Edit template';

  @override
  String get lawyerAssistTemplateName => 'Name';

  @override
  String get lawyerAssistTemplateNameHint => 'For example: Document reminder';

  @override
  String get lawyerAssistTemplateSection => 'Section';

  @override
  String get lawyerAssistTemplateLanguage => 'Language';

  @override
  String get lawyerAssistTemplateBody => 'Text';

  @override
  String get lawyerAssistTemplateBodyHint => 'Dear client, …';

  @override
  String get lawyerAssistTemplateInsert => 'Insert a field';

  @override
  String get lawyerAssistTemplateInsertNote =>
      'A field like “Client name” is added and filled when the text is prepared.';

  @override
  String get lawyerAssistTemplateSaved => 'Template saved';

  @override
  String get lawyerAssistTemplateDelete => 'Delete template';

  @override
  String get lawyerAssistTemplateDeleteText =>
      'The template is removed from the list. It can\'t be restored.';

  @override
  String get lawyerAssistTemplateDeleted => 'Template deleted';

  @override
  String get lawyerAssistTemplateErrName => 'Name must be 2–120 characters';

  @override
  String get lawyerAssistTemplateErrBody => 'Text must be 5–2000 characters';

  @override
  String lawyerAssistTemplateErrVariable(String names) {
    return 'Unknown field: $names. Use only fields from the list.';
  }

  @override
  String get lawyerAssistTemplateErrLimit =>
      'You have 200 templates. Delete ones you don\'t need.';

  @override
  String get lawyerAssistIntakeTitle => 'Client questions';

  @override
  String get lawyerAssistIntakeLead =>
      'Describe the situation. TH AI finds missing facts and gives you questions for the client, one by one.';

  @override
  String get lawyerAssistIntakeLeadContext =>
      'The chat with the client and the order details are used. You can add more about the situation.';

  @override
  String get lawyerAssistIntakeCase => 'Situation';

  @override
  String get lawyerAssistIntakeCaseHint => 'What did the client say? Briefly';

  @override
  String get lawyerAssistIntakeArea => 'Area';

  @override
  String get lawyerAssistIntakeAreaAuto => 'Let TH AI decide';

  @override
  String get lawyerAssistIntakeStart => 'Get questions';

  @override
  String get lawyerAssistIntakeCaseShort =>
      'Describe the situation in at least one sentence';

  @override
  String get lawyerAssistIntakeWorking => 'TH AI is preparing questions…';

  @override
  String lawyerAssistIntakeProgress(int done, int total) {
    return 'Answered: $done of $total';
  }

  @override
  String lawyerAssistIntakeQuestion(int n) {
    return 'Question $n';
  }

  @override
  String lawyerAssistIntakeWhy(String why) {
    return 'Why: $why';
  }

  @override
  String get lawyerAssistIntakeAnswer => 'Client\'s answer';

  @override
  String get lawyerAssistIntakeAnswerHint => 'Type the answer';

  @override
  String get lawyerAssistIntakeAnswerDocs => 'Which documents are there?';

  @override
  String get lawyerAssistIntakeAnswerPick => 'Choose';

  @override
  String get lawyerAssistIntakeAnswerDate => 'Choose a date';

  @override
  String get lawyerAssistIntakeSaveAnswer => 'Save answer';

  @override
  String get lawyerAssistIntakeSkip => 'Next question';

  @override
  String get lawyerAssistIntakeNoQuestions => 'No more questions';

  @override
  String get lawyerAssistIntakeNoQuestionsText =>
      'Prepare the summary or add more about the situation.';

  @override
  String get lawyerAssistIntakeFacts => 'Known facts';

  @override
  String get lawyerAssistIntakeMissing => 'Missing facts';

  @override
  String get lawyerAssistIntakeFlags => 'Pay attention';

  @override
  String get lawyerAssistIntakeDocs => 'Documents to ask for';

  @override
  String lawyerAssistIntakeSure(int percent) {
    return '$percent% sure';
  }

  @override
  String get lawyerAssistIntakeSummary => 'Summary';

  @override
  String get lawyerAssistIntakeSummaryWorking => 'Preparing the summary…';

  @override
  String get lawyerAssistIntakeSaveToFolder => 'Save to the client\'s folder';

  @override
  String get lawyerAssistIntakeSaved => 'Saved to the client\'s folder';

  @override
  String get lawyerAssistIntakeRestart => 'Start over';

  @override
  String get lawyerAssistIntakeTileLead => 'What to ask';

  @override
  String get lawyerAssistRecTileLead => 'Call and meeting text';

  @override
  String get lawyerAssistOrderAction => 'Questions';

  @override
  String get lawyerAssistRecTitle => 'Recording transcripts';

  @override
  String get lawyerAssistRecLead =>
      'Call and meeting recordings are turned into text and kept in the client\'s folder.';

  @override
  String get lawyerAssistRecSearch => 'Search in text';

  @override
  String get lawyerAssistRecEmpty => 'No recordings';

  @override
  String get lawyerAssistRecEmptyText =>
      'Upload audio and its text appears here.';

  @override
  String get lawyerAssistRecSearchEmpty => 'No recording contains this word';

  @override
  String get lawyerAssistRecUpload => 'Upload a recording';

  @override
  String get lawyerAssistRecFilterReady => 'Ready';

  @override
  String get lawyerAssistRecFilterWorking => 'In progress';

  @override
  String get lawyerAssistRecFilterFailed => 'Failed';

  @override
  String get lawyerAssistRecFilterOffered => 'Offered';

  @override
  String get lawyerAssistRecStatusQueued => 'Queued';

  @override
  String get lawyerAssistRecStatusProcessing => 'Transcribing';

  @override
  String get lawyerAssistRecStatusDone => 'Text ready';

  @override
  String get lawyerAssistRecStatusFailed => 'Transcription failed';

  @override
  String get lawyerAssistRecStatusOffered => 'Turn into text?';

  @override
  String get lawyerAssistRecStatusConsent => 'Consent needed';

  @override
  String get lawyerAssistRecStatusAudioDeleted => 'Audio deleted';

  @override
  String get lawyerAssistRecFromCall => 'Call';

  @override
  String get lawyerAssistRecFile => 'Audio file';

  @override
  String get lawyerAssistRecPickFile => 'Choose a file';

  @override
  String get lawyerAssistRecClient => 'Client';

  @override
  String get lawyerAssistRecClientNone => 'No client';

  @override
  String get lawyerAssistRecName => 'Title';

  @override
  String get lawyerAssistRecNameHint => 'For example: First meeting';

  @override
  String get lawyerAssistRecLanguage => 'Conversation language';

  @override
  String get lawyerAssistRecConsent => 'The other person agreed to be recorded';

  @override
  String get lawyerAssistRecConsentNote =>
      'Confirm consent — without it the recording is not transcribed.';

  @override
  String lawyerAssistRecUploading(int percent) {
    return 'Uploading… $percent%';
  }

  @override
  String get lawyerAssistRecUploaded =>
      'Uploaded. We\'ll let you know when the text is ready.';

  @override
  String get lawyerAssistRecErrFile => 'Choose an audio file';

  @override
  String get lawyerAssistRecErrTooLarge => 'The file is over 100 MB';

  @override
  String get lawyerAssistRecErrTooLong => 'The recording is over 180 minutes';

  @override
  String get lawyerAssistRecErrNotAudio =>
      'Only audio or video files can be uploaded';

  @override
  String get lawyerAssistRecAccept => 'Turn into text';

  @override
  String get lawyerAssistRecConsentGiven => 'Consent received';

  @override
  String get lawyerAssistRecConsentAsk =>
      'Confirm the other person agreed to the recording, then it is transcribed.';

  @override
  String get lawyerAssistRecFailedText => 'Couldn\'t transcribe. Try again.';

  @override
  String get lawyerAssistRecWorkingText =>
      'The text appears here when it\'s ready.';

  @override
  String get lawyerAssistRecOfferedText =>
      'The call was recorded with both sides\' consent. Turn it into text?';

  @override
  String get lawyerAssistRecText => 'Text';

  @override
  String get lawyerAssistRecTextEmpty => 'The text is empty';

  @override
  String get lawyerAssistRecEditText => 'Edit text';

  @override
  String get lawyerAssistRecTextSaved => 'Text saved';

  @override
  String get lawyerAssistRecVersions => 'Versions';

  @override
  String lawyerAssistRecVersion(int n) {
    return 'Version $n';
  }

  @override
  String get lawyerAssistRecVersionAuto => 'Automatic';

  @override
  String get lawyerAssistRecVersionEdit => 'Edited';

  @override
  String get lawyerAssistRecVersionImport => 'From the call';

  @override
  String get lawyerAssistRecConflictTitle => 'The text changed elsewhere';

  @override
  String get lawyerAssistRecConflictText =>
      'While you were editing, the text was saved on another device.';

  @override
  String get lawyerAssistRecConflictReload => 'Show the new one';

  @override
  String get lawyerAssistRecConflictMine => 'Keep mine';

  @override
  String get lawyerAssistRecSummary => 'Summary';

  @override
  String get lawyerAssistRecSummaryMake => 'Prepare a summary';

  @override
  String get lawyerAssistRecSummaryAgain => 'Prepare again';

  @override
  String get lawyerAssistRecSummaryWorking => 'Preparing the summary…';

  @override
  String get lawyerAssistRecActions => 'To do';

  @override
  String get lawyerAssistRecKeyFacts => 'Key facts';

  @override
  String get lawyerAssistRecRename => 'Rename';

  @override
  String get lawyerAssistRecRetranscribe => 'Transcribe again';

  @override
  String get lawyerAssistRecDeleteAudio => 'Delete audio only';

  @override
  String get lawyerAssistRecDeleteAudioText =>
      'The audio is deleted; the text and summary stay.';

  @override
  String get lawyerAssistRecDeleteAll => 'Delete recording';

  @override
  String get lawyerAssistRecDeleteAllText =>
      'The audio, text and summary are deleted. This can\'t be undone.';

  @override
  String get lawyerAssistRecDeleted => 'Recording deleted';

  @override
  String get lawyerAssistRecAudioDeleted => 'Audio deleted';

  @override
  String get lawyerAssistRecRetranscribing => 'Transcribing again';

  @override
  String get lawyerAssistRecErrBusy => 'The recording is being transcribed now';

  @override
  String get lawyerAssistRecErrNoAudio =>
      'The audio was deleted, so it can\'t be transcribed again';

  @override
  String get lawyerAssistRecErrNoText => 'The text must be ready first';

  @override
  String get lawyerAssistRecErrSummary =>
      'Couldn\'t prepare the summary now. Try again a bit later.';

  @override
  String lawyerAssistRecMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String lawyerAssistRecChars(int count) {
    return '$count chars';
  }

  @override
  String get lawyerProfileNew => 'New';

  @override
  String get lawyerProfileAreas => 'Practice areas';

  @override
  String get lawyerProfilePlace => 'Location';

  @override
  String get lawyerProfileLanguages => 'Languages';

  @override
  String get lawyerProfileOrganization => 'Organization';

  @override
  String get lawyerProfileVerifiedText => 'Passed a 4-step check';

  @override
  String lawyerProfileFactA11y(String label, String value) {
    return '$label: $value';
  }

  @override
  String lawyerProfileRatingA11y(String rating, String reviews) {
    return 'Rating $rating, $reviews';
  }

  @override
  String get lawyerTemplatesTitle => 'Document templates';

  @override
  String get lawyerTemplatesLead =>
      'Ready-made templates: search, pick an area and open the file you need.';

  @override
  String get lawyerTemplatesSearchHints =>
      'Document name, e.g. application or contract\nType a document name\nSearch';

  @override
  String get lawyerTemplatesSearchClear => 'Clear search';

  @override
  String get lawyerTemplatesAreas => 'Area';

  @override
  String lawyerTemplatesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count templates',
      one: '1 template',
    );
    return '$_temp0';
  }

  @override
  String get lawyerTemplatesCatCivil => 'Civil';

  @override
  String get lawyerTemplatesCatEconomic => 'Economic';

  @override
  String get lawyerTemplatesCatAdministrative => 'Administrative';

  @override
  String get lawyerTemplatesCatCriminal => 'Criminal';

  @override
  String get lawyerTemplatesLangUzCyrl => 'Uzbek (Cyrillic)';

  @override
  String get lawyerTemplatesLangUzLatn => 'Uzbek (Latin)';

  @override
  String get lawyerTemplatesLangRu => 'Russian';

  @override
  String get lawyerTemplatesLangEn => 'English';

  @override
  String get lawyerTemplatesDocx => 'DOCX';

  @override
  String lawyerTemplatesMore(int count, int left) {
    return 'Show $count more · $left left';
  }

  @override
  String get lawyerTemplatesMoreFailed => 'Couldn\'t load more';

  @override
  String get lawyerTemplatesEmpty => 'No templates yet';

  @override
  String get lawyerTemplatesEmptyText =>
      'Available document templates will appear here.';

  @override
  String lawyerTemplatesNoMatch(String query) {
    return 'Nothing found for “$query”';
  }

  @override
  String get lawyerTemplatesNoMatchText =>
      'Try another word or change the area.';

  @override
  String get lawyerTemplatesOpenFailed => 'Couldn\'t open the template file';

  @override
  String get lawyerTemplatesNoFile => 'This template doesn\'t have a file yet';

  @override
  String get lawyerTemplatesOpening => 'Opening';

  @override
  String get lawyerTemplatesSubtitle => 'Template';

  @override
  String get lawyerTemplatesShare => 'Share';

  @override
  String get lawyerTemplatesShareFailed => 'Couldn\'t share the file';

  @override
  String get lawyerTemplatesPlanTitle => 'Templates come with a plan';

  @override
  String get lawyerTemplatesPlanText =>
      'Choose a plan to download and fill in templates.';

  @override
  String get lawyerTemplatesPlanAction => 'See plans';

  @override
  String get lawyersTitle => 'Lawyers';

  @override
  String get lawyersSearchHint => 'Search for an advocate, lawyer or service';

  @override
  String get lawyersSearchAiHint =>
      'For example: I need a lawyer for a car accident';

  @override
  String get lawyersSearchClear => 'Clear';

  @override
  String get lawyersAiThinking => 'AI is finding matching specialists';

  @override
  String lawyersAiFound(int n) {
    return 'AI found $n matching specialists';
  }

  @override
  String get lawyersAiNone =>
      'AI found no matching specialists for this request';

  @override
  String get lawyersAiDisclaimer =>
      'This search only helps you find a matching lawyer; it is not legal advice.';

  @override
  String get lawyersAiSuggested => 'Matching services:';

  @override
  String lawyersAiMatch(int pct) {
    return '$pct% match';
  }

  @override
  String get lawyersAiPick => 'AI pick';

  @override
  String get lawyersAiReasons => 'Why it matches';

  @override
  String lawyersCount(int n) {
    return '$n specialists';
  }

  @override
  String get lawyersBuyAutoSeller =>
      'Tezkor Himoya picks the best-suited specialist';

  @override
  String get lawyersBuyAutoNote =>
      'Tezkor Himoya picks the specialist by service, factors and response speed. Tezkor Himoya sets the final price; the payment is taken in full and the specialist is chosen once it\'s confirmed.';

  @override
  String get lawyersBuyChooseMyself => 'I\'ll pick the specialist myself';

  @override
  String get lawyersAreaNoServices => 'No services in this area yet';

  @override
  String get lawyersAreaNoServicesText =>
      'Pick another area or see all specialists.';

  @override
  String get lawyersEmpty => 'No matching specialists';

  @override
  String get lawyersEmptyText => 'Change or clear the filters.';

  @override
  String get lawyersEmptyTextAi =>
      'Try the regular filters or ask an operator for help.';

  @override
  String get lawyersLoadMore => 'Show more';

  @override
  String get lawyersFilters => 'Filters';

  @override
  String get lawyersFiltersReset => 'Clear filters';

  @override
  String lawyersFiltersShow(int n) {
    return 'Show $n results';
  }

  @override
  String get lawyersFilterRegion => 'Region';

  @override
  String get lawyersFilterAllRegions => 'All regions';

  @override
  String get lawyersFilterSellerType => 'Specialist type';

  @override
  String get lawyersFilterAllSellerTypes => 'Advocates and lawyers';

  @override
  String get lawyersFilterArea => 'Area';

  @override
  String get lawyersFilterAllAreas => 'All areas';

  @override
  String get lawyersFilterExperience => 'Experience';

  @override
  String lawyersFilterExpN(int n) {
    return '$n+ years';
  }

  @override
  String get lawyersFilterRating => 'Rating';

  @override
  String get lawyersFilterPriceMax => 'Price (up to)';

  @override
  String get lawyersFilterAny => 'Any';

  @override
  String get lawyersFilterLanguage => 'Languages';

  @override
  String get lawyersKindAll => 'All';

  @override
  String get lawyersRoleAdvokat => 'Advocate';

  @override
  String get lawyersRoleYurist => 'Lawyer';

  @override
  String get lawyersRoleOrganization => 'Law firm';

  @override
  String get lawyersCardPromoted => 'Top';

  @override
  String lawyersCardPromotedService(String service) {
    return 'Top · $service';
  }

  @override
  String get lawyersCardNewSeller => 'Not rated yet';

  @override
  String lawyersCardReviews(int count) {
    return '$count ratings';
  }

  @override
  String lawyersCardExperience(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n years of experience',
      one: '$n year of experience',
    );
    return '$_temp0';
  }

  @override
  String get lawyersCardSuccess => 'success';

  @override
  String lawyersCardServicesMore(int n) {
    return '+$n';
  }

  @override
  String lawyersCardPriceFrom(String price) {
    return 'from $price UZS';
  }

  @override
  String get lawyersPriceAsk => 'Price on request';

  @override
  String get lawyersPriceCapped => 'Price lowered to the highest allowed';

  @override
  String get lawyersCardBusy => 'Busy now';

  @override
  String get lawyersCardDetails => 'Details';

  @override
  String get lawyersOnlineNow => 'Online, available now';

  @override
  String get lawyersVerifiedTitle => 'Specialist verified by Tezkor Himoya';

  @override
  String get lawyersVerifiedDescription =>
      'This badge means the specialist has passed Tezkor Himoya\'s four-step verification.';

  @override
  String get lawyersDetailNotFound => 'Specialist not found';

  @override
  String get lawyersDetailNotFoundText =>
      'The profile was removed from the marketplace or the link is wrong.';

  @override
  String get lawyersDetailBack => 'All specialists';

  @override
  String get lawyersDetailNoBio =>
      'The specialist has not written about themselves yet.';

  @override
  String get lawyersDetailBuy => 'Buy';

  @override
  String get lawyersDetailBought => 'Already bought';

  @override
  String get lawyersOpenOrder => 'Open the order';

  @override
  String get lawyersBlockedUnverified =>
      'The specialist isn\'t verified yet. Their service can\'t be bought for now.';

  @override
  String get lawyersBlockedBusy =>
      'The specialist is busy right now. Try again later.';

  @override
  String get lawyersBlockedOwn => 'This is your profile.';

  @override
  String get lawyersBlockedSeller => 'Only a client account can buy a service.';

  @override
  String get lawyersServicesTitle => 'Services';

  @override
  String get lawyersServicesLead =>
      'Pick a service. The specialist sets the price.';

  @override
  String get lawyersServicesEmpty => 'No services on sale right now.';

  @override
  String lawyersDeliveryDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Within $n days',
      one: 'Within $n day',
    );
    return '$_temp0';
  }

  @override
  String lawyersDeliveryHours(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Within $n hours',
      one: 'Within $n hour',
    );
    return '$_temp0';
  }

  @override
  String get lawyersReviewsTitle => 'Client reviews';

  @override
  String get lawyersReviewsEmpty => 'No reviews yet';

  @override
  String get lawyersReviewsEmptyText =>
      'Reviews appear here after the first orders.';

  @override
  String get lawyersReviewAnonymous => 'Client';

  @override
  String get lawyersReviewSellerReply => 'Specialist\'s reply';

  @override
  String get lawyersStatAdvocacy => 'Advocacy experience';

  @override
  String get lawyersStatPrior => 'Experience before advocacy';

  @override
  String lawyersStatYears(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n years',
      one: '$n year',
    );
    return '$_temp0';
  }

  @override
  String get lawyersStatRating => 'Rating';

  @override
  String get lawyersStatReviews => 'Ratings';

  @override
  String get lawyersStatExperience => 'Experience';

  @override
  String get lawyersStatCases => 'Cases handled';

  @override
  String get lawyersStatSuccess => 'Successful cases';

  @override
  String get lawyersStatCompleted => 'Orders completed';

  @override
  String get lawyersStatGathering => 'Stats are being collected';

  @override
  String get lawyersSafeTitle => 'Safe purchase';

  @override
  String get lawyersSafe1 =>
      'If the specialist doesn\'t take the order, we\'ll find another one or refund you.';

  @override
  String get lawyersSafe2 =>
      'The specialist can\'t see your phone number until you pay.';

  @override
  String get lawyersSafe3 =>
      'Your chat is saved in the app. Nothing you agree on gets lost.';

  @override
  String get lawyersPrivateChat => 'Private chat';

  @override
  String get lawyersPrivateChatHint => 'Paid private chat without an order';

  @override
  String get lawyersPrivateChatOpen => 'Open chat';

  @override
  String get lawyersPrivateChatPreparing => 'Preparing your secure chat…';

  @override
  String get lawyersPaymentPaid => 'Payment confirmed';

  @override
  String get lawyersPaymentMissing =>
      'The payment details are incomplete. Check the status or contact support.';

  @override
  String get lawyersPaymentUnavailable =>
      'The payment system isn\'t working right now. Please try again a bit later.';

  @override
  String get lawyersPaymentRecheck => 'Check now';

  @override
  String lawyersPaymentAmount(String amount) {
    return 'Amount: $amount';
  }

  @override
  String get lawyersAchievementsTitle => 'Professional achievements';

  @override
  String get lawyersAchievementsVerified => 'Verified by Tezkor Himoya';

  @override
  String lawyersAchievementsVerifiedOn(String date) {
    return 'Verified by Tezkor Himoya · $date';
  }

  @override
  String get lawyersShowMore => 'Show more';

  @override
  String get lawyersRatingTitle => 'How the rating is made';

  @override
  String get lawyersRatingLead =>
      'Only paid, completed services count; each factor is scored out of 100.';

  @override
  String lawyersRatingReviews(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n reviews',
      one: '$n review',
    );
    return '$_temp0';
  }

  @override
  String get lawyersRatingUnratedWhy => 'Not enough real reviews yet';

  @override
  String get lawyersRatingRanking => 'Ranking score';

  @override
  String get lawyersRatingFactorClientReviews => 'Client reviews';

  @override
  String get lawyersRatingFactorCompletion => 'Completed orders';

  @override
  String get lawyersRatingFactorAcceptance => 'Acceptance rate';

  @override
  String get lawyersRatingFactorResponse => 'Response speed';

  @override
  String get lawyersRatingFactorExperience => 'Verified experience';

  @override
  String get lawyersRatingFactorAchievements => 'Verified achievements';

  @override
  String get lawyersRatingFactorOther => 'Another factor';

  @override
  String get lawyersRatingCompleted => 'Completed orders';

  @override
  String get lawyersRatingResponse => 'Average response time';

  @override
  String lawyersRatingMinutes(int n) {
    return '$n min';
  }

  @override
  String lawyersRatingHours(String n) {
    return '$n h';
  }

  @override
  String get lawyersRatingExperience => 'Verified experience';

  @override
  String lawyersRatingYears(int n) {
    return '$n yr';
  }

  @override
  String get lawyersRatingNoExperience => 'Not verified yet';

  @override
  String lawyersRatingCalculatedAt(String date) {
    return 'Calculated $date';
  }

  @override
  String get lawyersBuyTitle => 'Buy a service';

  @override
  String get lawyersBuySeller => 'Specialist';

  @override
  String get lawyersBuyNote => 'Describe your problem and legal question';

  @override
  String get lawyersBuyNoteHint =>
      'For example: a dispute over a lease, the landlord will not return the deposit';

  @override
  String get lawyersBuySpeed => 'How soon should we contact you?';

  @override
  String get lawyersSpeedWithin15Min => 'Within 15 minutes';

  @override
  String get lawyersSpeedWithin1Hour => 'Within an hour';

  @override
  String get lawyersSpeedToday => 'Today';

  @override
  String get lawyersSpeedTomorrow => 'Tomorrow';

  @override
  String get lawyersBuySpeedHint => 'Choose';

  @override
  String get lawyersBuyChannel => 'How to contact you';

  @override
  String get lawyersBuyChannelHint =>
      'Usually it starts in the chat. If you prefer, the advocate will call you.';

  @override
  String get lawyersChannelChat => 'Chat';

  @override
  String get lawyersChannelAudio => 'Audio call';

  @override
  String get lawyersChannelVideo => 'Video call';

  @override
  String get lawyersBuyProviderTitle => 'Payment method';

  @override
  String get lawyersProviderTelegram => 'Telegram';

  @override
  String get lawyersProviderTelegramHint => 'An operator confirms';

  @override
  String get lawyersProviderPayme => 'Payme';

  @override
  String get lawyersProviderClick => 'Click';

  @override
  String get lawyersProviderAtmos => 'ATMOS';

  @override
  String get lawyersProviderOnlineHint => 'Card, online';

  @override
  String get lawyersBuyTotalFull => 'Payment · 100%';

  @override
  String get lawyersBuyTotalNote =>
      'Tezkor Himoya sets the price. The payment is taken in full; the specialist gets the request only once it\'s confirmed.';

  @override
  String get lawyersBuySubmit => 'Buy';

  @override
  String get lawyersBuyPricing => 'Calculating the price…';

  @override
  String lawyersBuyProviderOff(String provider) {
    return '$provider isn\'t working right now.';
  }

  @override
  String get lawyersBuyProviderOffText =>
      'No money was taken. You can continue with another payment method.';

  @override
  String get lawyersBuyProviderOffSupport =>
      'No money was taken. No other payment method is available right now. Please contact support.';

  @override
  String lawyersBuyProviderUseFallback(String provider) {
    return 'Pay with $provider';
  }

  @override
  String get lawyersBuyActive =>
      'You already have an active request for this specialist and service.';

  @override
  String get lawyersBuyActiveOpen => 'Open the existing order';

  @override
  String get lawyersBuyStaleSeller =>
      'The specialist or the service was not found. The list was refreshed.';

  @override
  String get lawyersBuyStaleService =>
      'The specialist no longer offers this service. Services were refreshed.';

  @override
  String get lawyersBuyPayTitle => 'Waiting for payment';

  @override
  String get lawyersBuyPayLeadClick =>
      'The full service price is paid via Click. Once the payment is confirmed, the request goes to the specialist.';

  @override
  String get lawyersBuyPayLeadAtmos =>
      'The full service price is paid via ATMOS. Once the payment is confirmed, the request goes to the specialist.';

  @override
  String get lawyersBuyPayLeadMissing =>
      'Your order was created. The payment page isn\'t ready yet.';

  @override
  String get lawyersBuyPayMissing =>
      'The payment details didn\'t arrive. Open the order or contact support.';

  @override
  String get lawyersBuyPaidTitle => 'Payment confirmed';

  @override
  String get lawyersBuyAcceptTitle =>
      'Payment confirmed, order sent to the specialist';

  @override
  String get lawyersBuyAcceptLead =>
      'The specialist accepts the request within 30 minutes. Then the protected chat opens.';

  @override
  String get lawyersBuyAcceptNote =>
      'If the specialist doesn\'t answer or declines, we\'ll find another one or refund you. You don\'t pay again.';

  @override
  String get lawyersBuyAcceptWait => 'Waiting for the specialist';

  @override
  String lawyersBuyAcceptLeft(String time) {
    return 'Specialist reply: $time left';
  }

  @override
  String get lawyersBuySentTitle => 'Sent to the specialist';

  @override
  String get lawyersBuyPending => 'Waiting for payment confirmation';

  @override
  String get lawyersBuyResolveTitle => 'We\'re keeping your order moving';

  @override
  String get lawyersBuyResolveLead =>
      'The chosen specialist couldn\'t take the order. Choose how to continue on the order page.';

  @override
  String get lawyersBuyCompletedTitle => 'This service is complete';

  @override
  String get lawyersBuyRejectedTitle => 'Request cancelled';

  @override
  String get lawyersBuyRejectedLead =>
      'The payment was not confirmed. Nothing was charged.';

  @override
  String get lawyersBuyToOrders => 'Go to my applications';

  @override
  String get lawyersOptionsTitle => 'Extra options';

  @override
  String get lawyersOptionsOptional =>
      'Optional. You can leave them all unselected';

  @override
  String lawyersOptionsPicked(int n) {
    return '$n selected';
  }

  @override
  String lawyersOptionPercent(String n) {
    return '+$n%';
  }

  @override
  String get lawyersOptionsBase => 'Base price';

  @override
  String get lawyersOptionsTotal => 'Final price';

  @override
  String get lawyersOptionsFailed => 'Couldn\'t load the options.';

  @override
  String get lawyersOptionsRecalc => 'Recalculate';

  @override
  String get lawyersOptionsOption => 'Add-on';

  @override
  String get lawyersErrOrderActive =>
      'You already have an active order for this service.';

  @override
  String get lawyersErrUnknownPriceOptions =>
      'One of the selected options is no longer available. The option list was refreshed.';

  @override
  String get lawyersErrDuplicatePriceOption =>
      'An option was selected twice. Check your selection.';

  @override
  String get lawyersErrNegativePriceAdjustment =>
      'An option can\'t lower the price. The option list was refreshed.';

  @override
  String get lawyersErrClientRequired => 'Sign in as a client to order.';

  @override
  String get lawyersErrSellerUnavailable =>
      'This specialist isn\'t taking orders right now.';

  @override
  String get lawyersErrFullPaymentRequired =>
      'The order has to be paid in full first.';

  @override
  String get lawyersErrProviderInvalid =>
      'This payment method isn\'t supported.';

  @override
  String get lawyersErrCurrencyNotSupported =>
      'Only UZS payments are possible for now.';

  @override
  String get lawyersErrProviderNotConfigured =>
      'This payment method isn\'t connected yet.';

  @override
  String get lawyersErrProviderUnavailable =>
      'The payment system is temporarily unavailable.';

  @override
  String get lawyersErrInvoiceRejected =>
      'The payment system didn\'t accept the invoice.';

  @override
  String get lawyersErrAttachmentsLimit => 'Too many files attached.';

  @override
  String get lawyersErrChannelInvalid => 'Choose the contact channel again.';

  @override
  String get lawyersErrSpeedInvalid => 'Choose the contact speed again.';

  @override
  String get lawyersLangUz => 'Uzbek';

  @override
  String get lawyersLangRu => 'Russian';

  @override
  String get lawyersLangEn => 'English';

  @override
  String get lawyersRegionTashkent => 'Tashkent city';

  @override
  String get lawyersRegionSamarkand => 'Samarkand';

  @override
  String get lawyersRegionFergana => 'Fergana';

  @override
  String get lawyersRegionBukhara => 'Bukhara';

  @override
  String get lawyersRegionNamangan => 'Namangan';

  @override
  String get lawyersRegionAndijan => 'Andijan';

  @override
  String get lawyersRegionKashkadarya => 'Kashkadarya';

  @override
  String get lawyersRegionKhorezm => 'Khorezm';

  @override
  String get lawyersRegionJizzakh => 'Jizzakh';

  @override
  String get lawyersRegionNavoi => 'Navoi';

  @override
  String get lawyersLegalLabor => 'Labor law';

  @override
  String get lawyersLegalFamily => 'Family law';

  @override
  String get lawyersLegalProperty => 'Real estate';

  @override
  String get lawyersLegalTraffic => 'Road accidents';

  @override
  String get lawyersLegalBusiness => 'Business & tax';

  @override
  String get lawyersLegalInheritance => 'Inheritance';

  @override
  String get lawyersLegalCriminal => 'Criminal cases';

  @override
  String get lawyersLegalConsumer => 'Consumer rights';

  @override
  String get lawyersSpecCriminal => 'Criminal cases';

  @override
  String get lawyersSpecEconomic => 'Economic cases';

  @override
  String get lawyersSpecCivil => 'Civil cases';

  @override
  String get lawyersSpecFamily => 'Family cases';

  @override
  String get lawyersSpecLabor => 'Labor disputes';

  @override
  String get lawyersSpecAdministrative => 'Administrative cases';

  @override
  String get lawyersSpecTax => 'Tax disputes';

  @override
  String get lawyersSpecIp => 'Intellectual property';

  @override
  String get lawyersSpecMigration => 'Migration & citizenship';

  @override
  String get lawyersSpecRealEstate => 'Real estate';

  @override
  String get lawyersCatOilaVaNikoh => 'Family and marriage';

  @override
  String get lawyersCatUyJoyVaKochmasMulk => 'Housing and real estate';

  @override
  String get lawyersCatQarzPulVaUndirish => 'Debts, money and recovery';

  @override
  String get lawyersCatSudVaNizolar => 'Courts and disputes';

  @override
  String get lawyersCatJinoyatIshlari => 'Criminal cases';

  @override
  String get lawyersCatMamuriyIshlar => 'Administrative cases';

  @override
  String get lawyersCatMehnatQonunchiligi => 'Employment law';

  @override
  String get lawyersCatBiznesOchishVaKompaniya => 'Starting a business';

  @override
  String get lawyersCatShartnomalar => 'Contracts';

  @override
  String get lawyersCatSoliqVaBojxona => 'Tax and customs';

  @override
  String get lawyersCatHujjatVaArizalar => 'Documents and applications';

  @override
  String get lawyersCatDavlatOrganlariBilanNizolar =>
      'Disputes with state bodies';

  @override
  String get lawyersCatMeros => 'Inheritance';

  @override
  String get lawyersCatZararVaIstemolchiHuquqlari =>
      'Damages and consumer rights';

  @override
  String get lawyersCatTadbirkorlikVaBiznesHimoyasi => 'Business protection';

  @override
  String get lawyersCatBrendIntellektualMulkVaInternet =>
      'Brands, IP and the internet';

  @override
  String get lawyersCatXorijVizaVaMigratsiya => 'Abroad, visas and migration';

  @override
  String get lawyersCatIqtisodBiznesVaQardorilikaOidIshlar =>
      'Economy, business and debt';

  @override
  String get lawyersCatLegalDocCriminal => 'Criminal';

  @override
  String get lawyersCatLegalDocAdministrative => 'Administrative';

  @override
  String get lawyersSearchShort =>
      'Problem, service or name\nService or name\nSearch';

  @override
  String get lawyersOnlineShort => 'Online';

  @override
  String get lawyersAboutTitle => 'About the specialist';

  @override
  String get lawyersDetailChooseService => 'Choose a service';

  @override
  String get lawyersReadMore => 'Read more';

  @override
  String get lawyersReadLess => 'Show less';

  @override
  String get lawyersBuyStepNote => 'Describe your problem';

  @override
  String get lawyersBuyStepContact => 'Contact';

  @override
  String get lawyersBuySummary => 'Payment details';

  @override
  String get lawyersBuyStepPay => 'Payment';

  @override
  String get lawyersBuyStepAccept => 'Specialist accepts';

  @override
  String get lawyersBuyStepChat => 'Secure chat';

  @override
  String lawyersCardServicesCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n services',
      one: '$n service',
    );
    return '$_temp0';
  }

  @override
  String get lawyersAllSpecialists => 'All specialists';

  @override
  String get lawyersCyberCategory => 'Cybercrime';

  @override
  String get lawyersLangKaa => 'Karakalpak';

  @override
  String get lawyersLangTr => 'Turkish';

  @override
  String get lawyersLangAr => 'Arabic';

  @override
  String get lawyersRegionTashkentRegion => 'Tashkent region';

  @override
  String get lawyersRegionKarakalpakstan => 'Republic of Karakalpakstan';

  @override
  String get lawyersRegionSyrdarya => 'Syrdarya';

  @override
  String get lawyersRegionSurkhandarya => 'Surkhandarya';

  @override
  String get lawyersSpecialistsTitle => 'Specialists';

  @override
  String get lawyersDutyLawyer => 'Urgent duty lawyer';

  @override
  String get lawyersDutyBadge => '24/7';

  @override
  String get lawyersCategoriesEmpty => 'No areas yet';

  @override
  String get lawyersCategorySpecialists => 'Specialists';

  @override
  String lawyersPriceThousands(int n) {
    return '${n}K';
  }

  @override
  String lawyersPriceMillions(int n) {
    return '${n}M';
  }

  @override
  String lawyersFilterPriceChip(String amount) {
    return 'up to $amount';
  }

  @override
  String get lawyersServiceOrder => 'Place an order';

  @override
  String get lawyersServicePriceTitle => 'Service price';

  @override
  String get lawyersServiceTermTitle => 'Service delivery time';

  @override
  String get lawyersServiceDocsTitle => 'Documents required for the service';

  @override
  String lawyersServiceDocsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n documents',
      one: '$n document',
    );
    return '$_temp0';
  }

  @override
  String get lawyersServiceDocsNone => 'None required';

  @override
  String get lawyersServiceAbout => 'More about the service';

  @override
  String get lawyersServiceAboutTitle => 'About the service';

  @override
  String get lawyersServiceFormat => 'Format';

  @override
  String get lawyersServiceFormatOnline => 'Online';

  @override
  String get lawyersServiceFormatOffline => 'Offline (in person)';

  @override
  String get lawyersServiceFormatHybrid => 'Online or offline';

  @override
  String get lawyersServiceExecutor => 'Performer';

  @override
  String get lawyersServiceExecLawyer => 'Lawyer';

  @override
  String get lawyersServiceExecAdvocate => 'Advocate';

  @override
  String get lawyersServiceExecAny => 'Lawyer or advocate';

  @override
  String get lawyersServiceExecCallCenter => 'On-duty lawyer';

  @override
  String get lawyersServiceExecAi => 'TH AI';

  @override
  String get lawyersServiceExecConstructor => 'You, with a ready template';

  @override
  String get lawyersServiceExecClient => 'You, with instructions';

  @override
  String get lawyersServiceExecMulti => 'Several specialists';

  @override
  String get lawyersServiceSellerNote => 'Specialist\'s note';

  @override
  String get lawyersServiceAdvokatOnly => 'Advocates only';

  @override
  String lawyersServiceDays(String value) {
    return 'Within $value days';
  }

  @override
  String get lawyersServiceOptionsHint =>
      'Options are chosen when you place the order';

  @override
  String get lawyersServicePriceAskHint =>
      'The price of this service is negotiated. It can\'t be bought in the app.';

  @override
  String get lawyersServiceBought =>
      'You already have an open order for this service';

  @override
  String get lawyersServiceGone => 'This service isn\'t available right now.';

  @override
  String get lawyersServiceReviewsTitle => 'Specialist rating and reviews';

  @override
  String get lawyersServiceOffersTitle => 'Specialists offering this service';

  @override
  String get lawyersServiceShare => 'Share';

  @override
  String lawyersServiceShareText(String service, String name) {
    return '$service — $name (Tezkor Himoya)';
  }

  @override
  String get lawyersServiceOtherSpecialists => 'Other specialists';

  @override
  String get lawyersServiceWrite => 'Message the specialist';

  @override
  String get lawyersServicePriceAskChatHint =>
      'You agree the price with the specialist. Message them first.';

  @override
  String get lawyersServiceAutoPriceHint =>
      'The price depends on the specialist. Choose one yourself.';

  @override
  String get lawyersRatingLeadV4 =>
      'Each criterion is scored out of 5. Only paid and completed services count.';

  @override
  String lawyersRatingShare(String percent) {
    return 'weight $percent';
  }

  @override
  String lawyersRatingCompleteness(String percent) {
    return '$percent complete';
  }

  @override
  String get lawyersRatingInitial => 'starting score';

  @override
  String lawyersRatingStarsA11y(String stars, String count) {
    return '$stars-star reviews: $count';
  }

  @override
  String lawyersRatingCriterionA11y(String label, String score) {
    return '$label: $score out of 5';
  }

  @override
  String get lawyersRatingFactorWorkQuality => 'Work quality';

  @override
  String get lawyersRatingFactorDocuments => 'Documents';

  @override
  String get lawyersCatalogAutoPick => 'Tezkor Himoya picks the specialist';

  @override
  String get legalTitle => 'Legal documents';

  @override
  String get legalIndexSubtitle =>
      'The current documents that govern your use of the Tezkor Himoya platform.';

  @override
  String legalVersion(String version) {
    return 'Version $version';
  }

  @override
  String get legalEmpty => 'No documents have been published yet.';

  @override
  String get legalNotFound =>
      'This document is no longer in effect or has moved.';

  @override
  String get legalLoadError => 'Couldn\'t load the list of documents.';

  @override
  String legalFallbackNote(String language) {
    return 'This document is shown in Uzbek because the $language translation is not published yet.';
  }

  @override
  String get legalFallbackShort => 'In Uzbek';

  @override
  String get legalLangRu => 'Russian';

  @override
  String get legalLangEn => 'English';

  @override
  String get legalDocTerms => 'Terms of use';

  @override
  String get legalDocPrivacy => 'Privacy policy';

  @override
  String get legalDocOffer => 'User agreement';

  @override
  String get legalDocCookie => 'Cookie policy';

  @override
  String get legalDocRemoteAssistance => 'Remote assistance consent';

  @override
  String get legalDocPaymentRefund => 'Payment, refund and warranty rules';

  @override
  String get legalDocRules => 'Platform rules';

  @override
  String get legalDocPersonalData => 'Consent to personal data processing';

  @override
  String get legalTermsHint =>
      'The main documents on using Tezkor Himoya are collected here. Tap a document to read it.';

  @override
  String legalTermsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count documents',
      one: '$count document',
    );
    return '$_temp0';
  }

  @override
  String get legalGateTitle => 'Please accept our legal documents';

  @override
  String get legalGateTitleUpdated => 'Our legal documents have been updated';

  @override
  String get legalGateText =>
      'To keep using Tezkor Himoya, please read and accept the current versions of the documents below.';

  @override
  String get legalGateAccept => 'Accept and continue';

  @override
  String get legalGateLogout => 'Log out';

  @override
  String get legalGateSos => 'Need urgent help? SOS';

  @override
  String get legalGateEmpty =>
      'The list of documents to accept hasn\'t loaded yet.';

  @override
  String get legalGateAgree => 'I have read and accept the documents above';

  @override
  String get liveSttDictate => 'Dictate';

  @override
  String get liveSttLanguage => 'Dictation language';

  @override
  String get liveSttListening => 'Speak…';

  @override
  String get liveSttFinishing => 'Turning speech into text…';

  @override
  String get liveSttDone => 'Done';

  @override
  String get liveSttCancel => 'Cancel';

  @override
  String get liveSttShort => 'Hold the button and speak';

  @override
  String get liveSttEmpty =>
      'No speech heard. Please say it again, more clearly.';

  @override
  String get liveSttIncomplete =>
      'Part of the speech wasn\'t written. Check and complete the text.';

  @override
  String liveSttMaxDuration(int minutes) {
    return '$minutes minutes passed, dictation stopped. Tap again to continue.';
  }

  @override
  String get liveSttLost =>
      'The connection dropped. Check the text and continue.';

  @override
  String get liveSttBusy =>
      'Dictation is busy right now. Please try again shortly.';

  @override
  String liveSttRateSeconds(int seconds) {
    return 'Too many attempts. Try again in $seconds s.';
  }

  @override
  String liveSttRateMinutes(int minutes) {
    return 'Too many attempts. Try again in $minutes min.';
  }

  @override
  String get liveSttDuplicate =>
      'Dictation is open on another device. Finish it there first.';

  @override
  String get liveSttInCall => 'You can\'t dictate during a call';

  @override
  String get liveSttMicBusy =>
      'The microphone is busy. Please try again shortly.';

  @override
  String get liveSttFailed =>
      'Couldn\'t turn speech into text. Please try again.';

  @override
  String get liveSttSaveFailed =>
      'Couldn\'t save the language. Please try again.';

  @override
  String liveSttLanguageA11y(String name) {
    return 'Dictation language: $name';
  }

  @override
  String get liveSttMicDenied =>
      'To dictate text, allow Tezkor Himoya to use the microphone in your phone settings.';

  @override
  String get meetingsTitle => 'Meetings';

  @override
  String get meetingsNew => 'New meeting';

  @override
  String get meetingsFilterActive => 'Live';

  @override
  String get meetingsFilterScheduled => 'Scheduled';

  @override
  String get meetingsFilterPast => 'Past';

  @override
  String get meetingsHistory => 'Call history';

  @override
  String get meetingsEmptyTitle => 'No meetings yet';

  @override
  String get meetingsEmptyText =>
      'Meetings you started or were invited to will show up here.';

  @override
  String get meetingsEmptyActive => 'No meetings are live right now.';

  @override
  String get meetingsEmptyScheduled => 'No scheduled meetings.';

  @override
  String get meetingsEmptyPast => 'Finished meetings will show up here.';

  @override
  String get meetingsUnavailableTitle => 'Couldn\'t open meetings';

  @override
  String get meetingsUnavailableText => 'Try again a little later.';

  @override
  String get meetingsClosed => 'Meetings open once your account is verified.';

  @override
  String get meetingsUntitled => 'Untitled meeting';

  @override
  String get meetingsHostedByYou => 'You\'re the host';

  @override
  String meetingsHostedBy(String name) {
    return 'Host: $name';
  }

  @override
  String meetingsParticipants(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n participants',
      one: '$n participant',
    );
    return '$_temp0';
  }

  @override
  String get meetingsJoin => 'Join';

  @override
  String get meetingsRejoin => 'Rejoin';

  @override
  String get meetingsStateLive => 'Live';

  @override
  String meetingsSince(String time) {
    return 'since $time';
  }

  @override
  String meetingsOpensAt(String time) {
    return 'Opens at $time';
  }

  @override
  String meetingsOpensOn(String date) {
    return 'Opens $date';
  }

  @override
  String meetingsStartsInMin(int n) {
    return 'in $n min';
  }

  @override
  String meetingsStartsInHour(int n) {
    return 'in $n h';
  }

  @override
  String meetingsStartsInDay(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'in $n days',
      one: 'in $n day',
    );
    return '$_temp0';
  }

  @override
  String get meetingsJoinClosed => 'You can\'t join right now';

  @override
  String get meetingsReady => 'It\'s time to start';

  @override
  String get meetingsEnded => 'Ended';

  @override
  String meetingsEndedFor(String duration) {
    return 'Ended · $duration';
  }

  @override
  String get meetingsCancelled => 'Cancelled';

  @override
  String get meetingsExpired => 'Expired';

  @override
  String get meetingsMissed => 'Missed';

  @override
  String get meetingsResumeTitle => 'The meeting is still going. Rejoin?';

  @override
  String get meetingsResumeAction => 'Rejoin';

  @override
  String get meetingsJoinFailed =>
      'Couldn\'t connect to the meeting. Try again.';

  @override
  String get meetingsVideo => 'Video';

  @override
  String get meetingsAudio => 'Audio';

  @override
  String get meetingsNewLead =>
      'Start a multi-participant video meeting and invite people.';

  @override
  String get meetingsNameLabel => 'Meeting title';

  @override
  String get meetingsNameHint => 'e.g. Case consultation';

  @override
  String meetingsNameAuto(String title) {
    return 'If left empty: $title';
  }

  @override
  String get meetingsPeopleLabel => 'Participants';

  @override
  String get meetingsPeopleAdd => 'Add participant';

  @override
  String get meetingsPeopleMore => 'Add more';

  @override
  String get meetingsPeopleNeed => 'Select at least 1 participant.';

  @override
  String meetingsPeopleRemove(String name) {
    return 'Remove $name';
  }

  @override
  String get meetingsSellerHint =>
      'You\'ll be the host. Search your clients, advocates and lawyers by name or phone.';

  @override
  String get meetingsOrderCallsHint =>
      'Start a call with a client from the chat of a paid order.';

  @override
  String meetingsLimit(int n) {
    return 'The meeting lasts up to $n minutes';
  }

  @override
  String get meetingsStart => 'Start meeting';

  @override
  String meetingsDefaultTitle(String name) {
    return 'Video meeting with $name';
  }

  @override
  String meetingsDefaultTitleMore(String name, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Video meeting with $name and $n others',
      one: 'Video meeting with $name and $n other',
    );
    return '$_temp0';
  }

  @override
  String get meetingsDefaultTitleNoName => 'Video meeting';

  @override
  String get meetingsPlanTitle => 'Meetings need a plan';

  @override
  String get meetingsPlanText =>
      'Your plan doesn\'t include meetings or the limit is used up.';

  @override
  String get meetingsPlanAction => 'Choose a plan';

  @override
  String get meetingsNoPermission =>
      'You don\'t have permission to start meetings.';

  @override
  String get meetingsBackendMissing => 'This feature isn\'t turned on yet.';

  @override
  String get meetingsStartFailed => 'The meeting didn\'t start';

  @override
  String get meetingsPickTitle => 'Select participants';

  @override
  String get meetingsPickSearch => 'Name, phone or ID';

  @override
  String get meetingsPickHint => 'Type a name, phone or Tezkor Himoya ID.';

  @override
  String get meetingsPickEmpty => 'Nobody found';

  @override
  String get meetingsPeopleSearchClosed =>
      'People search is closed for your account.';

  @override
  String get meetingsPickDone => 'Done';

  @override
  String meetingsPickDoneCount(int n) {
    return 'Done · $n';
  }

  @override
  String get meetingsPickSelected => 'Selected';

  @override
  String get meetingsRoleClient => 'Client';

  @override
  String get meetingsRoleAdvokat => 'Advocate';

  @override
  String get meetingsRoleYurist => 'Lawyer';

  @override
  String get meetingsRoleOperator => 'Operator';

  @override
  String get meetingsLogOutgoing => 'Outgoing';

  @override
  String get meetingsLogAnswered => 'Answered';

  @override
  String get meetingsLogDeclined => 'Declined';

  @override
  String get meetingsLogMissed => 'Missed';

  @override
  String get meetingsLogRinging => 'In progress';

  @override
  String get meetingsLogToday => 'Today';

  @override
  String get meetingsLogYesterday => 'Yesterday';

  @override
  String get meetingsLogEmptyTitle => 'No calls yet';

  @override
  String get meetingsLogEmptyText =>
      'Your calls and meetings will show up here.';

  @override
  String get meetingsLogOpenChat => 'Open chat';

  @override
  String get meetingsJoining => 'Connecting to the meeting…';

  @override
  String get meetingsJoinEndedTitle => 'The meeting has ended';

  @override
  String get meetingsJoinEndedText =>
      'This meeting has already ended or was cancelled.';

  @override
  String get meetingsJoinNotFound =>
      'The meeting wasn\'t found or isn\'t open to you.';

  @override
  String meetingsDurSec(int n) {
    return '$n sec';
  }

  @override
  String meetingsDurMin(int n) {
    return '$n min';
  }

  @override
  String meetingsDurHour(int n) {
    return '$n h';
  }

  @override
  String get navWorkspaceScanner => 'Document scanner';

  @override
  String get newOrderArrivedTitle => 'You have a new order';

  @override
  String get newOrderOfferTitle => 'A new order for you';

  @override
  String newOrderSoonTitle(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes minutes left to answer',
      one: '$minutes minute left to answer',
    );
    return '$_temp0';
  }

  @override
  String get newOrderLater => 'Later';

  @override
  String newOrderOthers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count more new orders',
      one: '$count more new order',
    );
    return '$_temp0';
  }

  @override
  String get newOrderGoneTitle => 'No answer needed now';

  @override
  String get newOrderGoneText => 'The order was settled elsewhere';

  @override
  String get newOrderBannerTitle => 'New order';

  @override
  String get newOrderBannerOpen => 'View';

  @override
  String get newOrderUrgentTitle => 'An urgent request was assigned to you';

  @override
  String get newOrderUrgentText => 'Open it and contact the client';

  @override
  String get newOrderDocTitle => 'New document request';

  @override
  String get newOrderDocText => 'Whoever takes it first does it';

  @override
  String get newOrderLiveAccepted => 'Order accepted';

  @override
  String get newOrderLiveDeclined => 'Order declined';

  @override
  String get newOrderLiveTaken => 'Another specialist took the order';

  @override
  String get newOrderLiveReassigned => 'The order went to another specialist';

  @override
  String get newOrderRevokedText => 'You no longer need to answer this order.';

  @override
  String get newOrderLiveCancelled => 'The order was cancelled';

  @override
  String get newOrderLiveClosed => 'No answer needed now';

  @override
  String newOrderLiveMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+$count orders',
      one: '+$count order',
    );
    return '$_temp0';
  }

  @override
  String get newOrderLiveAnswer => 'Answer';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get notificationsSettings => 'Notification preferences';

  @override
  String get notificationsMarkAll => 'Mark all read';

  @override
  String get notificationsMarkShown => 'Mark shown as read';

  @override
  String get notificationsEmpty =>
      'No notifications.\nUpdates about your cases and payments will appear here.';

  @override
  String get notificationsNoMatch =>
      'Nothing in this section yet.\nPick another one.';

  @override
  String notificationsUnreadCount(int count) {
    return '$count unread';
  }

  @override
  String get notificationsCatAll => 'All';

  @override
  String get notificationsCatOrders => 'Orders';

  @override
  String get notificationsCatPayments => 'Payments';

  @override
  String get notificationsCatChat => 'Messages';

  @override
  String get notificationsCatDocuments => 'Documents';

  @override
  String get notificationsCatSystem => 'Tezkor Himoya';

  @override
  String get notificationsCatMarketing => 'Offers and discounts';

  @override
  String notificationsVia(String list) {
    return 'via $list';
  }

  @override
  String get notificationsChannelInApp => 'In-app';

  @override
  String get notificationsChannelPush => 'Push';

  @override
  String get notificationsChannelTelegram => 'Telegram';

  @override
  String get notificationsChannelEmail => 'Email';

  @override
  String get notificationsChannelSms => 'SMS';

  @override
  String get notificationsChannelSecureChat => 'Secure chat';

  @override
  String get notificationsChannelMeetingInvite => 'Meeting invite';

  @override
  String get notificationsDeliveryDelivered => 'Delivered';

  @override
  String get notificationsDeliveryPending => 'Waiting for delivery';

  @override
  String get notificationsDeliveryFailed => 'Not delivered';

  @override
  String get notificationsDeliveryUnknown => 'Status unknown';

  @override
  String get notificationsChatBlocked => 'The message was sent for moderation.';

  @override
  String get notificationsPrefsChannels => 'Channels';

  @override
  String get notificationsPrefsChannelsLead => 'Where notifications arrive';

  @override
  String get notificationsPrefsTopics => 'Topics';

  @override
  String get notificationsPrefsTopicsLead => 'What to tell you about';

  @override
  String get notificationsPrefPush => 'Push';

  @override
  String get notificationsPrefSms => 'SMS';

  @override
  String get notificationsPrefTelegram => 'Telegram';

  @override
  String get notificationsPrefEmail => 'Email';

  @override
  String get notificationsPrefOrders => 'Orders';

  @override
  String get notificationsPrefPayments => 'Payments';

  @override
  String get notificationsPrefMessages => 'Messages';

  @override
  String get notificationsPrefMarketing => 'Offers and discounts';

  @override
  String get notificationsPrefTelegramHint => 'Telegram isn\'t connected';

  @override
  String get notificationsPrefSmsHint =>
      'SMS is used only as a fallback for critical events.';

  @override
  String get notificationsPrefSaveFailed => 'Couldn\'t save';

  @override
  String get notificationsEvMarketplacePurchaseRejectedTitle =>
      'Service request cancelled';

  @override
  String notificationsEvMarketplacePurchaseRejectedBody(String service) {
    return '«$service»: payment not confirmed, nothing was charged.';
  }

  @override
  String get notificationsEvMarketplaceOrderPaidTitle =>
      'New marketplace order';

  @override
  String notificationsEvMarketplaceOrderPaidBody(String body) {
    return 'A new order with a confirmed payment: $body';
  }

  @override
  String get notificationsEvMarketplacePurchaseApprovedTitle =>
      'Service activated';

  @override
  String notificationsEvMarketplacePurchaseApprovedBody(String service) {
    return '«$service»: payment confirmed, the chat is open.';
  }

  @override
  String get notificationsEvMarketplacePurchaseRequestedTitle =>
      'Service request sent';

  @override
  String notificationsEvMarketplacePurchaseRequestedBody(String service) {
    return '«$service»: waiting for payment confirmation.';
  }

  @override
  String get notificationsEvOrderCreatedTitle => 'Order created';

  @override
  String notificationsEvOrderCreatedBody(
    String service,
    String order,
    String status,
  ) {
    return 'Order $order for “$service” was created. Status: $status.';
  }

  @override
  String get notificationsEvOrderAssignedTitle => 'New order';

  @override
  String notificationsEvOrderAssignedBody(String service, String order) {
    return 'You have a new order: “$service” ($order).';
  }

  @override
  String get notificationsEvOrderAcceptedTitle => 'Order accepted';

  @override
  String notificationsEvOrderAcceptedBody(String order) {
    return 'The professional accepted your order $order.';
  }

  @override
  String get notificationsEvOrderDeclinedTitle => 'Order declined';

  @override
  String notificationsEvOrderDeclinedBody(String order) {
    return 'The professional declined your order $order. You can pick another specialist.';
  }

  @override
  String get notificationsEvOrderStatusChangedTitle => 'Order status updated';

  @override
  String notificationsEvOrderStatusChangedBody(String order, String status) {
    return 'Order $order status: $status.';
  }

  @override
  String get notificationsEvMilestonePaidTitle => 'Milestone paid';

  @override
  String notificationsEvMilestonePaidBody(String milestone, String order) {
    return 'Payment received for milestone “$milestone” ($order).';
  }

  @override
  String get notificationsEvMilestoneReleasedTitle =>
      'Milestone payment released';

  @override
  String notificationsEvMilestoneReleasedBody(String milestone, String order) {
    return 'The payment for milestone “$milestone” was released to you ($order).';
  }

  @override
  String get notificationsEvPaymentPaidTitle => 'Payment received';

  @override
  String notificationsEvPaymentPaidBody(String amount) {
    return 'Your payment of UZS $amount was accepted.';
  }

  @override
  String get notificationsEvOrderPaymentUpdatedTitle => 'Order payment updated';

  @override
  String notificationsEvOrderPaymentUpdatedBody(
    String order,
    String paymentStatus,
  ) {
    return 'Order $order payment status: $paymentStatus.';
  }

  @override
  String get notificationsEvDocumentPaymentCreatedTitle =>
      'Document payment created';

  @override
  String notificationsEvDocumentPaymentCreatedBody(String doc, String amount) {
    return 'A payment of UZS $amount is pending for “$doc”.';
  }

  @override
  String get notificationsEvDocumentRequestCreatedTitle =>
      'Document request created';

  @override
  String notificationsEvDocumentRequestCreatedBody(String doc, String status) {
    return 'Request “$doc” was received. Status: $status.';
  }

  @override
  String get notificationsEvDocumentRequestFileReadyTitle => 'Document ready';

  @override
  String notificationsEvDocumentRequestFileReadyBody(String doc) {
    return 'Document “$doc” is ready. You can download it.';
  }

  @override
  String get notificationsEvContractSignatureOtpTitle => 'Signing code';

  @override
  String get notificationsEvContractSignatureOtpBody =>
      'A confirmation code for signing the contract was sent.';

  @override
  String get notificationsEvSecureChatMessageTitle => 'New message';

  @override
  String get notificationsEvMeetingInviteTitle => 'Video meeting invite';

  @override
  String notificationsEvMeetingInviteBody(String caller) {
    return '$caller invited you to a meeting.';
  }

  @override
  String get notificationsEvCallMissedTitle => 'Missed call';

  @override
  String notificationsEvCallMissedBodyAudio(String caller) {
    return 'Audio call from $caller.';
  }

  @override
  String notificationsEvCallMissedBodyVideo(String caller) {
    return 'Video call from $caller.';
  }

  @override
  String get notificationsEvMeetingInProgressTitle => 'Meeting in progress';

  @override
  String get notificationsEvMeetingInProgressBody => 'You have not joined yet.';

  @override
  String get notificationsEvCalendarEventCreatedTitle => 'Calendar event added';

  @override
  String notificationsEvCalendarEventCreatedBody(String eventTitle) {
    return '“$eventTitle” was added to your calendar.';
  }

  @override
  String get notificationsEvCalendarEventUpdatedTitle =>
      'Calendar event updated';

  @override
  String notificationsEvCalendarEventUpdatedBody(
    String eventTitle,
    String status,
  ) {
    return '“$eventTitle” was updated. Status: $status.';
  }

  @override
  String get notificationsEvUrgentAdvokatGroupAssignedTitle =>
      'You were picked for a group meeting';

  @override
  String get notificationsEvUrgentDirectionClassifiedTitle => 'Topic specified';

  @override
  String get notificationsEvSosRequestTitle => 'SOS request';

  @override
  String notificationsEvSosRequestBody(String sos) {
    return 'New SOS request: $sos.';
  }

  @override
  String get notificationsEvUpsellRedeemedTitle => 'Offer purchased';

  @override
  String notificationsEvUpsellRedeemedBody(String offer) {
    return 'A client purchased your offer “$offer”.';
  }

  @override
  String get notificationsEvSellerRegisterApprovedTitle =>
      'Application approved';

  @override
  String get notificationsEvSellerRegisterApprovedBody =>
      'Your profile was approved by an admin. The full cabinet is now available.';

  @override
  String get notificationsEvSellerRegisterRejectedTitle =>
      'Application rejected';

  @override
  String notificationsEvSellerRegisterRejectedBody(String reason) {
    return 'Your application was rejected. Reason: $reason';
  }

  @override
  String get notificationsOrderStatusNew => 'New';

  @override
  String get notificationsOrderStatusWaitingInfo => 'Waiting for details';

  @override
  String get notificationsOrderStatusWaitingDocs => 'Waiting for documents';

  @override
  String get notificationsOrderStatusWaitingPayment => 'Awaiting payment';

  @override
  String get notificationsOrderStatusPendingPayment => 'Awaiting payment';

  @override
  String get notificationsOrderStatusPaymentPending => 'Awaiting payment';

  @override
  String get notificationsOrderStatusFullPaymentRequired =>
      'Awaiting full payment';

  @override
  String get notificationsOrderStatusPending => 'Awaiting the specialist';

  @override
  String get notificationsOrderStatusCancellationReview =>
      'Cancellation under review';

  @override
  String get notificationsOrderStatusSellerSelection => 'Choosing a performer';

  @override
  String get notificationsOrderStatusSentToSeller => 'Sent to the performer';

  @override
  String get notificationsOrderStatusPaid => 'Paid';

  @override
  String get notificationsOrderStatusAccepted => 'Accepted';

  @override
  String get notificationsOrderStatusStarted => 'Work started';

  @override
  String get notificationsOrderStatusInProgress => 'In progress';

  @override
  String get notificationsOrderStatusResultReady => 'Result ready';

  @override
  String get notificationsOrderStatusQualityCheck => 'Quality check';

  @override
  String get notificationsOrderStatusDelivered => 'Delivered';

  @override
  String get notificationsOrderStatusClientConfirmation =>
      'Waiting for your confirmation';

  @override
  String get notificationsOrderStatusCompleted => 'Completed';

  @override
  String get notificationsOrderStatusRated => 'Rated';

  @override
  String get notificationsOrderStatusLost => 'Did not go ahead';

  @override
  String get notificationsOrderStatusCancelled => 'Cancelled';

  @override
  String get notificationsOrderStatusDeclined => 'Declined';

  @override
  String get notificationsOrderStatusResolutionRequired =>
      'Awaiting a decision';

  @override
  String get notificationsOrderStatusRefundPending => 'Refund in progress';

  @override
  String get notificationsOrderStatusRefunded => 'Refunded';

  @override
  String get notificationsOrderStatusReassigned =>
      'Passed to another specialist';

  @override
  String get notificationsPayStatusPaid => 'Paid';

  @override
  String get notificationsPayStatusAdvancePaid => 'Advance paid';

  @override
  String get notificationsPayStatusPartialPaid => 'Partially paid';

  @override
  String get notificationsPayStatusPending => 'Pending';

  @override
  String get notificationsPayStatusUnpaid => 'Unpaid';

  @override
  String get notificationsPayStatusRefunded => 'Refunded';

  @override
  String get notificationsPayStatusFailed => 'Failed';

  @override
  String get notificationsToday => 'Today';

  @override
  String get notificationsYesterday => 'Yesterday';

  @override
  String get notificationsEarlier => 'Earlier';

  @override
  String get notificationsTgConnect => 'Connect';

  @override
  String get notificationsTgHintClient =>
      'Not connected. Important notifications reach Telegram even when the app is closed.';

  @override
  String get notificationsTgHintSeller =>
      'Not connected. Get new orders and answer deadlines in Telegram even when the app is closed.';

  @override
  String get notificationsTgLinkedBadge => 'Connected';

  @override
  String get notificationsTgRelink => 'Link a different Telegram account';

  @override
  String get notificationsTgLinkTitle => 'Tap Start in the bot';

  @override
  String get notificationsTgLinkText =>
      'Open the link and tap Start in the Tezkor Himoya bot. Your account links automatically.';

  @override
  String get notificationsTgRelinkHint =>
      'Tap Start in the bot from the other Telegram account, then tap Done.';

  @override
  String get notificationsTgOpen => 'Open in Telegram';

  @override
  String get notificationsTgCopy => 'Copy the link';

  @override
  String get notificationsTgCopied => 'Link copied';

  @override
  String get notificationsTgOtherDevice =>
      'If Telegram is on another device, copy the link and open it there.';

  @override
  String notificationsTgTimeLeft(String time) {
    return 'The link is valid for $time';
  }

  @override
  String get notificationsTgWaiting => 'Waiting for confirmation from Telegram';

  @override
  String get notificationsTgExpiredTitle => 'The link has expired';

  @override
  String get notificationsTgExpiredText =>
      'Get a new link. It is valid for 10 minutes.';

  @override
  String get notificationsTgRegenerate => 'Get a new link';

  @override
  String get notificationsTgCancel => 'Cancel';

  @override
  String get notificationsTgDone => 'Done';

  @override
  String get notificationsTgLinkedMsg => 'Your Telegram account is linked';

  @override
  String get notificationsTgErrStart =>
      'Couldn\'t get a link. Please try again.';

  @override
  String get notificationsTgErrUnavailable =>
      'The Telegram bot isn\'t available right now. Please try again later.';

  @override
  String notificationsTgRetryIn(String time) {
    return 'You can try again in $time';
  }

  @override
  String get notificationsSearchHint => 'Search notifications';

  @override
  String get notificationsSearchClear => 'Clear search';

  @override
  String get notificationsSearchEmptyTitle => 'No matching notifications';

  @override
  String get notificationsSearchEmptyText =>
      'Try another word or clear the search.';

  @override
  String get notificationsSearchLoadedOnly =>
      'Searching the loaded notifications. To include older ones, tap Load more below.';

  @override
  String get notificationsTgOpenFailed =>
      'Couldn\'t open Telegram. Copy the link and open it in Telegram.';

  @override
  String get notificationsTgConnectFull => 'Connect Telegram';

  @override
  String get notificationsEvTranscriptionCallReadyTitle =>
      'Call transcript is ready';

  @override
  String get notificationsEvTranscriptionCallReadyBody =>
      'The call recording has been converted to text.';

  @override
  String get notificationsEvTranscriptionFileReadyTitle => 'File text is ready';

  @override
  String get notificationsEvTranscriptionFileReadyBody =>
      'The file has been converted to text.';

  @override
  String get notificationsEvTranscriptionCallFailedTitle =>
      'The call could not be converted to text';

  @override
  String get notificationsEvTranscriptionFileFailedTitle =>
      'The file could not be converted to text';

  @override
  String get notificationsEvTranscriptionFailedBody => 'Try again.';

  @override
  String get notificationsEvPaymentPaidBodyPlain =>
      'Your payment was received.';

  @override
  String get orderLiveHeadline => 'Order';

  @override
  String get orderLiveStepPaid => 'Payment';

  @override
  String get orderLiveStepAccepted => 'Accepted';

  @override
  String get orderLiveStepWork => 'In progress';

  @override
  String get orderLiveStepResult => 'Result';

  @override
  String get orderLiveLeft => 'left';

  @override
  String get orderLiveAwaiting => 'Waiting for the specialist';

  @override
  String get orderLiveReassigning => 'Finding another specialist';

  @override
  String get orderLiveResolving => 'A Tezkor Himoya operator is on it';

  @override
  String get orderLiveAccepted => 'The specialist accepted';

  @override
  String get orderLiveStarting => 'Work starts soon';

  @override
  String orderLiveStartingWith(String name) {
    return '$name · starting soon';
  }

  @override
  String get orderLiveOpenChat => 'Open chat';

  @override
  String get orderLiveWorking => 'The specialist is working';

  @override
  String get orderLiveDueLeft => 'until delivery';

  @override
  String get orderLivePaused => 'Waiting for the extra payment';

  @override
  String get orderLiveChoose => 'Choose how to continue';

  @override
  String get orderLiveChooseHint => 'The specialist couldn\'t accept';

  @override
  String get orderLiveChooseOver => 'The time to choose is over';

  @override
  String get orderLiveChooseOverHint => 'An operator will contact you';

  @override
  String get orderLiveReview => 'Your cancellation request is under review';

  @override
  String get orderLiveRate => 'Rate the work';

  @override
  String get orderLiveRateAction => 'Rate';

  @override
  String get orderLiveDone => 'Work completed';

  @override
  String get orderLiveCancelled => 'Order cancelled';

  @override
  String get orderLiveRefund => 'Your payment will be refunded';

  @override
  String orderLiveMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+$count orders',
      one: '+$count order',
    );
    return '$_temp0';
  }

  @override
  String get orderMoneyPriceTitle => 'Price breakdown';

  @override
  String get orderMoneyPartBase => 'Service base price';

  @override
  String get orderMoneyPartOption => 'Selected extra';

  @override
  String get orderMoneyPartDiscount => 'Discount';

  @override
  String get orderMoneyPartOther => 'Other part';

  @override
  String get orderMoneyBase => 'Base price';

  @override
  String get orderMoneyOptions => 'Extras the client chose';

  @override
  String get orderMoneyFactors => 'Factors that set the price limit';

  @override
  String get orderMoneyModRegion => 'Region';

  @override
  String get orderMoneyModExperience => 'Experience';

  @override
  String orderMoneyModExperienceRange(int min, int max) {
    return '$min–$max years of experience';
  }

  @override
  String orderMoneyModExperienceFrom(int min) {
    return '$min+ years of experience';
  }

  @override
  String orderMoneyModExperienceYears(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n years of experience',
      one: '$n year of experience',
    );
    return '$_temp0';
  }

  @override
  String get orderMoneyModSellerPremium => 'Strong results';

  @override
  String get orderMoneyModClientRating => 'High rating';

  @override
  String get orderMoneyModSector => 'Field experience';

  @override
  String get orderMoneyModReferral => 'Referral discount';

  @override
  String get orderMoneyModDiscount => 'Discount';

  @override
  String get orderMoneyModOther => 'Additional factor';

  @override
  String get orderMoneyRange => 'Allowed range';

  @override
  String get orderMoneySelected => 'Price you set';

  @override
  String get orderMoneyFinal => 'Final price';

  @override
  String get orderMoneyCapped => 'The price was lowered to the allowed limit.';

  @override
  String get orderMoneyHistorical =>
      'Older order. The price was recorded under the rules of that time.';

  @override
  String get orderMoneyYours => 'Your share';

  @override
  String get orderMoneyCommission => 'Tezkor Himoya commission';

  @override
  String orderMoneyCommissionPct(String percent) {
    return 'Tezkor Himoya commission · $percent%';
  }

  @override
  String get orderMoneyNet => 'You receive';

  @override
  String orderMoneyNetShort(String amount) {
    return 'yours $amount';
  }

  @override
  String get orderMoneyPayments => 'Client payments';

  @override
  String get orderMoneyPayment => 'Payment';

  @override
  String get orderMoneyPaySupplemental => 'Extra payment';

  @override
  String get orderMoneyPayPaid => 'Paid';

  @override
  String get orderMoneyPayPending => 'Pending';

  @override
  String get orderMoneyPayFailed => 'Failed';

  @override
  String get orderMoneyPayCancelled => 'Cancelled';

  @override
  String get orderMoneyPayRefunded => 'Refunded';

  @override
  String get orderMoneyPayPartlyRefunded => 'Partially refunded';

  @override
  String get orderMoneyPayExpired => 'Expired';

  @override
  String get orderMoneySettlement => 'Settlement';

  @override
  String get orderMoneySettlePending => 'Pending';

  @override
  String get orderMoneySettleHeld => 'On hold';

  @override
  String get orderMoneySettleComplaintHold => 'On hold due to a complaint';

  @override
  String get orderMoneySettleReworkHold => 'On hold until the rework is done';

  @override
  String get orderMoneySettleRefundRequired => 'To be refunded to the client';

  @override
  String get orderMoneySettleReady => 'Ready for release';

  @override
  String get orderMoneySettleReleased => 'Ready to transfer';

  @override
  String get orderMoneySettleSettled => 'Transferred';

  @override
  String get orderMoneySettleRefunded => 'Refunded to the client';

  @override
  String get orderMoneyPayoutsTitle => 'Your payouts';

  @override
  String get orderMoneyStageAccept => 'On acceptance';

  @override
  String get orderMoneyStageChecklist => 'First stage';

  @override
  String get orderMoneyStageCompletion => 'Final payout';

  @override
  String get orderMoneyStageOther => 'Another stage';

  @override
  String orderMoneyStagePct(String stage, String percent) {
    return '$stage · $percent%';
  }

  @override
  String get orderMoneyWhenAccept => 'For accepting the order';

  @override
  String get orderMoneyWhenChecklist => 'When the first-stage items are done';

  @override
  String get orderMoneyWhenCompletion =>
      'After completion, once the 15-minute rating window closes';

  @override
  String get orderMoneyStatusDue => 'Will be paid';

  @override
  String get orderMoneyStatusProcessing => 'Transferring';

  @override
  String get orderMoneyStatusFailed =>
      'Transfer problem, an operator will resolve it';

  @override
  String get orderMoneyStatusRecovery => 'Being recovered';

  @override
  String get orderMoneyStatusReview => 'Under review';

  @override
  String get orderMoneyStatusHeld => 'On hold';

  @override
  String get orderMoneyStatusPaid => 'Paid';

  @override
  String orderMoneyStatusPaidAt(String date) {
    return 'Paid · $date';
  }

  @override
  String get orderMoneyStatusOther => 'Pending';

  @override
  String get orderMoneyPlanned => 'Planned';

  @override
  String get orderMoneyPlanWaiting => 'Waiting for the condition';

  @override
  String get orderMoneyPlanManual => 'Not triggered automatically';

  @override
  String get orderMoneyPlanHeld => 'On hold';

  @override
  String get orderMoneyManualNote =>
      'This order\'s checklist has no first-stage items, so the first-stage payout isn\'t triggered automatically.';

  @override
  String get orderMoneyNoPlan =>
      'This order records no payout plan. Only the payouts already created are shown.';

  @override
  String get orderMoneyHeldWindow =>
      'The client has 15 minutes to rate or complain. The final payout is released after that.';

  @override
  String get orderMoneyHeldComplaint =>
      'A client complaint is being reviewed. The final payout is held until it\'s resolved.';

  @override
  String get orderMoneyHeldRework =>
      'The work is being redone. The final payout is held until it\'s finished.';

  @override
  String orderMoneyReleaseAfter(String date) {
    return 'Around $date';
  }

  @override
  String get orderMoneyLoadError => 'Couldn\'t load the payouts';

  @override
  String orderMoneyGroupFirst(String percent) {
    return 'First stage · $percent%';
  }

  @override
  String orderMoneyGroupFinal(String percent) {
    return 'Final · $percent%';
  }

  @override
  String get orderMoneyGroupFirstLead =>
      'Once every item is done or skipped with a reason, the payout goes to your balance.';

  @override
  String get orderMoneyGroupFinalLead =>
      'The final items before you hand over the work.';

  @override
  String orderMoneyGroupSkipped(int n) {
    return '$n skipped with a reason';
  }

  @override
  String orderMoneyGroupTodo(int n, String share) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Finish $n more items',
      one: 'Finish $n more item',
    );
    return '$_temp0 and $share will be credited to you immediately.';
  }

  @override
  String orderMoneyGroupFinalWhen(String share) {
    return '$share is paid once the order is completed and the client\'s 15-minute rating window closes.';
  }

  @override
  String orderMoneyGroupUnstaged(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n items have',
      one: '$n item has',
    );
    return '$_temp0 no payout stage set. They count toward the final payout.';
  }

  @override
  String get orderMoneyBadgeOpenFirst => 'In progress';

  @override
  String get orderMoneyBadgeOpenFinal => 'After completion';

  @override
  String get orderMoneyBadgeRecording => 'Stage done';

  @override
  String get orderMoneyBadgeSending => 'On its way';

  @override
  String get orderMoneyBadgePaid => 'In your balance';

  @override
  String get orderMoneyBadgeIssue => 'Delayed';

  @override
  String get orderMoneyBadgeHeld => 'On hold';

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
    return '$percent% stage done';
  }

  @override
  String get orderMoneyCheerFinalDone => 'Final stage done';

  @override
  String orderMoneyCheerSending(String share) {
    return '$share is on its way to your balance';
  }

  @override
  String orderMoneyCheerPaid(String share) {
    return '$share credited to your balance';
  }

  @override
  String get orderMoneyCheerFinalIssue => 'The final payout is delayed';

  @override
  String get orderMoneyCheerFinalHeld => 'The final payout is on hold';

  @override
  String get orderMoneyCheerRecordingText =>
      'The payout will show here as soon as Tezkor Himoya records it.';

  @override
  String get orderMoneyCheerSendingText =>
      'Stage done. Once the money lands, this will say “In your balance”.';

  @override
  String get orderMoneyCheerPaidText =>
      'Nice work! The money is already in your balance.';

  @override
  String get orderMoneyCheerIssueText =>
      'The transfer hit a problem. A Tezkor Himoya operator is sorting it out.';

  @override
  String get orderMoneyCheerHeldText =>
      'The payout is on hold for now. Its status will update here.';

  @override
  String get orderMoneyCheerFinalSendingText =>
      'The order is completed and the 15-minute window has closed.';

  @override
  String get orderMoneyCheerFinalPaidText =>
      'Every payout for this order is done.';

  @override
  String get orderMoneyCheerFinalHeldText =>
      'The reason is shown under “Your payouts”.';

  @override
  String orderMoneySectionTitle(String title, String percent) {
    return '$title · $percent%';
  }

  @override
  String get orderMoneySectionUntitled => 'Stage';

  @override
  String get orderMoneySectionLoose => 'Other items';

  @override
  String orderMoneySectionTodo(int n, String share) {
    return 'Finish $n more item(s) and $share goes to payout.';
  }

  @override
  String orderMoneySectionWhenDone(String share) {
    return '$share is sent as soon as the stage items are done.';
  }

  @override
  String orderMoneySectionWhenDelayed(String share) {
    return '$share is sent 15 minutes after the service is completed.';
  }

  @override
  String get orderMoneySectionOpen => 'In progress';

  @override
  String get orderMoneySectionSending => 'Ready for payout';

  @override
  String get orderMoneySectionReleased => 'Sent for payout';

  @override
  String orderMoneySectionReleasedAt(String date) {
    return 'Sent for payout · $date';
  }

  @override
  String get orderMoneySectionHeld => 'On hold until the complaint is resolved';

  @override
  String get orderMoneySectionCancelled => 'Cancelled';

  @override
  String orderMoneySectionToast(String title, String amount) {
    return '“$title” is done: $amount has been sent for payout.';
  }

  @override
  String orderMoneySectionToastPlain(String amount) {
    return 'Stage done: $amount has been sent for payout.';
  }

  @override
  String orderMoneyLedgerGross(String gross, String commission) {
    return 'Total $gross · commission −$commission';
  }

  @override
  String get orderMoneyPlanTitle => 'Payout plan';

  @override
  String get orderMoneyPlanLead =>
      'The client\'s payment reaches you in stages.';

  @override
  String get orderMoneyPlanAccept => 'On acceptance';

  @override
  String get orderMoneyPlanAcceptWhen =>
      'Sent as soon as you accept the order.';

  @override
  String get orderMoneyPlanSectionWhen =>
      'Sent once the section\'s items are done.';

  @override
  String get orderMoneyPlanDelayedWhen =>
      'Sent 15 minutes after the service is completed.';

  @override
  String orderMoneyPlanExample(String price, String percent) {
    return 'Example: at a price of $price, the commission is $percent%.';
  }

  @override
  String get orderMoneyPlanOpen => 'Payout plan';

  @override
  String get ordersTitle => 'My applications';

  @override
  String get ordersTabAll => 'All';

  @override
  String get ordersTabActive => 'Active';

  @override
  String get ordersTabCompleted => 'Completed';

  @override
  String get ordersStagePending => 'Waiting for payment confirmation';

  @override
  String get ordersPhasePending => 'Awaiting payment';

  @override
  String get ordersPhasePaid => 'Paid';

  @override
  String get ordersPhaseInProgress => 'In progress';

  @override
  String get ordersPhaseReview => 'Cancellation under review';

  @override
  String get ordersPhaseCompleted => 'Completed';

  @override
  String get ordersPhaseRated => 'Rated';

  @override
  String get ordersPhaseCancelled => 'Cancelled';

  @override
  String get ordersPhaseAccepting => 'Waiting for the specialist to accept';

  @override
  String get ordersPhaseRefundPending => 'Refund in progress';

  @override
  String get ordersPhaseRefunded => 'Refunded';

  @override
  String get ordersPhasePartlyRefunded => 'Partially refunded';

  @override
  String get ordersLeadRefundPending =>
      'You chose a full refund. An operator processes it manually; the status updates here.';

  @override
  String get ordersLeadRefunded =>
      'Order closed: the amount you paid was refunded in full.';

  @override
  String get ordersStepRequest => 'Request';

  @override
  String get ordersStepPayment => 'Payment';

  @override
  String get ordersStepWork => 'In progress';

  @override
  String get ordersStepDone => 'Result';

  @override
  String ordersStepCount(int n) {
    return '$n/4';
  }

  @override
  String get ordersStageTextMatching => 'Choosing a specialist';

  @override
  String get ordersStageTextWork => 'Specialist at work';

  @override
  String get ordersEmptyText =>
      'Once you order a service, you can follow every step of your application here.';

  @override
  String get ordersEmptyTab => 'No applications in this section';

  @override
  String get ordersWaitNote =>
      'You\'ll see any change right here. If you have questions, contact support.';

  @override
  String get ordersPriceSafe => 'Guaranteed by Tezkor Himoya';

  @override
  String get ordersOpenChat => 'Open chat';

  @override
  String get ordersViewChat => 'View chat';

  @override
  String get ordersChatReadOnly =>
      'The order is completed. The chat is read-only.';

  @override
  String get ordersCancel => 'Cancel';

  @override
  String get ordersCancelTitle => 'Cancel the purchase';

  @override
  String get ordersCancelLead =>
      'The request and the payment will be cancelled. Nothing was charged.';

  @override
  String get ordersCancelPaidLead =>
      'The order will be cancelled. We will tell you the next steps for the payment separately.';

  @override
  String get ordersReason => 'Reason';

  @override
  String get ordersReasonHint => 'For example: I changed my mind';

  @override
  String get ordersCancelConfirm => 'Yes, cancel';

  @override
  String get ordersCancelling => 'Cancelling…';

  @override
  String get ordersKeep => 'Back';

  @override
  String get ordersMissingTitle => 'Order not found';

  @override
  String get ordersMissingText =>
      'This order is not in your list. Go back to the list and pick the order again.';

  @override
  String get ordersBackToList => 'My service orders';

  @override
  String get ordersRefresh => 'Refresh';

  @override
  String get ordersFactsTitle => 'About the order';

  @override
  String get ordersFactStatus => 'Status';

  @override
  String get ordersFactPackage => 'Package';

  @override
  String get ordersFactSellerPhone => 'Specialist\'s phone';

  @override
  String get ordersPhoneHidden => 'Opens after payment';

  @override
  String get ordersPhoneServiceClosed =>
      'The service is closed. The number is hidden.';

  @override
  String get ordersFactChannel => 'Contact';

  @override
  String get ordersFactTime => 'Convenient time';

  @override
  String get ordersFactNote => 'Your note';

  @override
  String get ordersFactContactSpeed => 'Contact speed';

  @override
  String get ordersChannelChat => 'Chat';

  @override
  String get ordersChannelAudio => 'Audio call';

  @override
  String get ordersChannelVideo => 'Video call';

  @override
  String get ordersChannelMeeting => 'Meeting';

  @override
  String get ordersOptionsTitle => 'Selected options';

  @override
  String get ordersOption => 'Option';

  @override
  String get ordersAwaitingOver =>
      'The specialist didn\'t answer in time. A Tezkor Himoya operator will take over your order.';

  @override
  String get ordersAwaitingPaid =>
      'We\'ve received the full payment. Nothing more is due. The protected chat opens once the specialist accepts.';

  @override
  String get ordersReplacementTitle => 'Your order went to another specialist';

  @override
  String get ordersReplacementPaymentKept =>
      'Your payment still stands. No extra payment is needed.';

  @override
  String get ordersReplacementPrivacy =>
      'The new specialist won\'t see your earlier chat.';

  @override
  String get ordersReplacementChatLater =>
      'A fresh chat and calls open once the specialist accepts.';

  @override
  String get ordersStartWaitClient => 'Waiting for the specialist to start';

  @override
  String get ordersDeadlinePaused => 'Deadline paused';

  @override
  String get ordersDeadlinePausedText =>
      'Time does not run while the cancellation request is under review.';

  @override
  String ordersDueOn(String date) {
    return 'Due $date';
  }

  @override
  String get ordersOverdue => 'Overdue';

  @override
  String ordersPayLeadOnline(String provider) {
    return 'Finish paying on the $provider page. Once the provider confirms, the request goes to the specialist.';
  }

  @override
  String ordersPayProceed(String provider) {
    return 'Pay with $provider';
  }

  @override
  String get ordersSupPending => 'Supplemental payment pending';

  @override
  String get ordersSupPendingText =>
      'The specialist asked for payment for an extra option. Work is paused until it\'s paid.';

  @override
  String get ordersSupApproved => 'Supplemental payment confirmed';

  @override
  String get ordersSupApprovedText =>
      'The new total is in effect and work continues.';

  @override
  String get ordersSupRejected => 'Supplemental payment rejected';

  @override
  String get ordersSupRejectedText => 'Work continues on the original terms.';

  @override
  String get ordersSupEscalated => 'Supplemental payment passed to an operator';

  @override
  String get ordersSupEscalatedText =>
      'The request wasn\'t paid in time. An operator will now sort it out.';

  @override
  String get ordersSupExpired => 'Supplemental payment expired';

  @override
  String get ordersSupExpiredText => 'The request wasn\'t paid in time.';

  @override
  String get ordersSupCancelled => 'Supplemental payment cancelled';

  @override
  String get ordersSupCancelledText =>
      'An operator replaced or cancelled the request.';

  @override
  String get ordersSupAmount => 'Extra amount';

  @override
  String get ordersSupNewTotal => 'New total';

  @override
  String get ordersSupOptions => 'Extra options';

  @override
  String ordersSupPay(String provider) {
    return 'Pay with $provider';
  }

  @override
  String get ordersResultTitle => 'Work result';

  @override
  String get ordersResultFile => 'Result file';

  @override
  String get ordersResultDownload => 'Download';

  @override
  String get ordersResultFailed =>
      'Couldn\'t download the file. Please try again.';

  @override
  String get ordersRatingTitle => 'Rate the work';

  @override
  String get ordersRatingLead =>
      'Rating stays open for 15 minutes after completion. A 1–2 rating is sent to the quality team as a complaint.';

  @override
  String ordersRatingGiven(int n) {
    return 'Your rating: $n / 5';
  }

  @override
  String get ordersRatingThanks => 'Thank you! Your rating was received.';

  @override
  String get ordersRatingComplaintMade =>
      'Your low rating went to the quality team. An operator will contact you.';

  @override
  String get ordersRatingClosed => 'The 15-minute rating window has closed.';

  @override
  String get ordersRatingError => 'Couldn\'t send the rating. Try again.';

  @override
  String ordersRatingStar(int n) {
    return '$n of 5';
  }

  @override
  String get ordersRatingLabel1 => 'Very poor';

  @override
  String get ordersRatingLabel2 => 'Poor';

  @override
  String get ordersRatingLabel3 => 'Average';

  @override
  String get ordersRatingLabel4 => 'Good';

  @override
  String get ordersRatingLabel5 => 'Excellent';

  @override
  String get ordersRatingCommentLabel => 'Comment';

  @override
  String get ordersRatingLowHint =>
      'Your comment goes to the quality team with the complaint.';

  @override
  String get ordersRatingLowPh => 'What went wrong?';

  @override
  String get ordersRatingCommentPh => 'Your feedback about the specialist';

  @override
  String get ordersRatingSubmit => 'Send rating';

  @override
  String get ordersRatingSending => 'Sending…';

  @override
  String ordersRatingLeft(String time) {
    return '$time left to rate';
  }

  @override
  String get ordersComplaintLead => 'Unhappy with the service?';

  @override
  String get ordersComplaintOpen => 'File a complaint';

  @override
  String get ordersComplaintTitle => 'What went wrong';

  @override
  String get ordersComplaintAsk => 'What went wrong?';

  @override
  String get ordersComplaintExample =>
      'For example: the result isn\'t what was agreed, or the deadline was missed.';

  @override
  String ordersComplaintHint(int n) {
    return 'At least $n characters. A Tezkor Himoya operator reviews every complaint.';
  }

  @override
  String get ordersComplaintSend => 'Send complaint';

  @override
  String get ordersComplaintSending => 'Sending…';

  @override
  String get ordersComplaintCancel => 'Cancel';

  @override
  String get ordersComplaintPending =>
      'An operator is reviewing your complaint. The specialist isn\'t paid until there\'s a decision.';

  @override
  String get ordersComplaintClosed => 'The time to complain has passed.';

  @override
  String get ordersComplaintError =>
      'Couldn\'t send the complaint. Please try again.';

  @override
  String get ordersReviewProblemTitle => 'Something wrong?';

  @override
  String get ordersReviewProblemLead =>
      'If the work can\'t continue, ask to cancel. An operator will review it.';

  @override
  String get ordersReviewRequest => 'Ask to cancel';

  @override
  String get ordersReviewDialogTitle => 'Ask to cancel the order';

  @override
  String get ordersReviewDialogLead =>
      'You can\'t cancel paid work yourself. Describe the reason in detail. An operator will review it, and the deadline is paused until a decision.';

  @override
  String get ordersReviewReason => 'Reason';

  @override
  String ordersReviewReasonShort(int n) {
    return 'Describe the reason in more detail: at least $n characters.';
  }

  @override
  String get ordersReviewSubmit => 'Send the request';

  @override
  String get ordersReviewSending => 'Sending…';

  @override
  String get ordersReviewError =>
      'Couldn\'t send the request. Please try again.';

  @override
  String get ordersReviewAlreadyOpen =>
      'A cancellation request for this order is already open.';

  @override
  String get ordersReviewTitle => 'Cancellation request under review';

  @override
  String get ordersReviewBySeller =>
      'The specialist asked to cancel the order. An operator will contact both sides. The deadline is paused.';

  @override
  String get ordersReviewByMe =>
      'Your request went to an operator. The deadline is paused until a decision.';

  @override
  String get ordersReviewReasonLabel => 'Reason';

  @override
  String ordersReviewSent(String date) {
    return 'Sent $date';
  }

  @override
  String get ordersReviewResolvedTitle =>
      'Decision on the cancellation request';

  @override
  String get ordersReviewResolvedNote => 'Operator\'s note';

  @override
  String ordersReviewNewPrice(String price) {
    return 'New price: $price';
  }

  @override
  String get ordersReviewDiscussionText =>
      'The decision is discussed in a separate chat. The main chat stays as it is.';

  @override
  String get ordersReviewDiscussionOpen => 'Open the chat with the operator';

  @override
  String get ordersReviewDiscussionClosed =>
      'The operator closed the discussion. You can read the history but not send new messages.';

  @override
  String get ordersReviewDiscussionHistory => 'Discussion history';

  @override
  String get ordersOutcomeContinue => 'The work continues.';

  @override
  String get ordersOutcomeNewPrice => 'A new price was set for the order.';

  @override
  String get ordersOutcomeCancel => 'The order was cancelled.';

  @override
  String get ordersOutcomeReassign =>
      'The order was reassigned to another specialist.';

  @override
  String get ordersOutcomeRefund => 'A refund has been started.';

  @override
  String get ordersOutcomeOther =>
      'See the order for the details of the decision.';

  @override
  String get ordersCancelledTitle => 'This order is closed';

  @override
  String get ordersCancelledText =>
      'You can choose another specialist for the same matter in the catalogue.';

  @override
  String get ordersCancelledFind => 'Find another specialist';

  @override
  String ordersHoursLeft(int h, int m) {
    return '$h h $m min left';
  }

  @override
  String ordersMinutesLeft(int m) {
    return '$m min left';
  }

  @override
  String get ordersTimeUp => 'Time\'s up';

  @override
  String get ordersPaused => 'Work paused';

  @override
  String get ordersRework => 'Being redone';

  @override
  String get ordersFileOpenFailed => 'Couldn\'t open the file.';

  @override
  String get ordersStatusNew => 'New';

  @override
  String get ordersStatusWaitingInfo => 'Waiting for details';

  @override
  String get ordersStatusWaitingDocs => 'Waiting for documents';

  @override
  String get ordersStatusWaitingPayment => 'Awaiting payment';

  @override
  String get ordersStatusPendingPayment => 'Awaiting payment';

  @override
  String get ordersStatusPaymentPending => 'Awaiting payment';

  @override
  String get ordersStatusFullPaymentRequired => 'Awaiting full payment';

  @override
  String get ordersStatusPending => 'Awaiting the specialist';

  @override
  String get ordersStatusCancellationReview => 'Cancellation under review';

  @override
  String get ordersStatusSellerSelection => 'Choosing a specialist';

  @override
  String get ordersStatusSentToSeller => 'Sent to the specialist';

  @override
  String get ordersStatusPaid => 'Paid';

  @override
  String get ordersStatusAccepted => 'Accepted';

  @override
  String get ordersStatusStarted => 'Work started';

  @override
  String get ordersStatusInProgress => 'In progress';

  @override
  String get ordersStatusResultReady => 'Result ready';

  @override
  String get ordersStatusQualityCheck => 'Quality check';

  @override
  String get ordersStatusDelivered => 'Delivered';

  @override
  String get ordersStatusClientConfirmation => 'Waiting for your confirmation';

  @override
  String get ordersStatusCompleted => 'Completed';

  @override
  String get ordersStatusRated => 'Rated';

  @override
  String get ordersStatusLost => 'Did not go ahead';

  @override
  String get ordersStatusCancelled => 'Cancelled';

  @override
  String get ordersStatusDeclined => 'Declined';

  @override
  String get ordersStatusResolutionRequired => 'Awaiting a decision';

  @override
  String get ordersStatusRefundPending => 'Refund in progress';

  @override
  String get ordersStatusRefunded => 'Refunded';

  @override
  String get ordersStatusReassigned => 'Passed to another specialist';

  @override
  String get ordersResolutionTitle => 'Order status';

  @override
  String get ordersResolutionTitleChoose => 'We\'re keeping your order moving';

  @override
  String get ordersResolutionTitleRefund => 'Your money is on its way back';

  @override
  String get ordersResolutionTitleClosed => 'Order closed';

  @override
  String get ordersResolutionTitleReassign => 'A new specialist';

  @override
  String get ordersResolutionTitleExpired => 'The time to choose has passed';

  @override
  String get ordersResolutionLeadChoose =>
      'The chosen specialist can\'t take this order right now. Your payment is kept safe. Choose how to continue.';

  @override
  String get ordersResolutionLeadRefund => 'Refund in progress.';

  @override
  String get ordersResolutionLeadClosed =>
      'You chose a full refund. This order is now closed.';

  @override
  String get ordersResolutionLeadReassign =>
      'The order stays the same. Only the specialist changes.';

  @override
  String get ordersResolutionLeadWorking =>
      'A Tezkor Himoya operator is handling your order. Updates will appear here.';

  @override
  String get ordersResolutionExpired =>
      'The time to choose has passed. An operator will contact you.';

  @override
  String ordersResolutionDeadline(String time) {
    return 'Time left to choose: $time';
  }

  @override
  String get ordersResolutionFromOperator => 'From a Tezkor Himoya operator';

  @override
  String get ordersResolutionChooseLabel => 'Choose how to continue';

  @override
  String get ordersResolutionChoiceReassign => 'Another specialist';

  @override
  String get ordersResolutionChoiceRefund => 'Full refund';

  @override
  String get ordersResolutionChoiceTextReassign =>
      'Another suitable specialist takes the order. The order, chat and documents stay as they are.';

  @override
  String get ordersResolutionChoiceTextRefund =>
      'The order closes and the amount you paid comes back in full.';

  @override
  String get ordersResolutionChoiceMetaReassign => 'No extra charge';

  @override
  String get ordersResolutionConfirmReassign => 'Choose another specialist?';

  @override
  String get ordersResolutionConfirmRefund => 'Choose a full refund?';

  @override
  String get ordersResolutionConfirmTextReassign =>
      'The best eligible specialist other than the previous one is chosen.';

  @override
  String get ordersResolutionConfirmTextRefund =>
      'The order closes and the paid amount is refunded in full.';

  @override
  String get ordersResolutionSubmitReassign => 'Another specialist';

  @override
  String get ordersResolutionSubmitRefund => 'Choose the refund';

  @override
  String get ordersResolutionBack => 'Back';

  @override
  String get ordersResolutionNote => 'Note';

  @override
  String get ordersResolutionNotePh => 'Anything the operator should know';

  @override
  String get ordersResolutionError => 'Couldn\'t send your choice';

  @override
  String get ordersResolutionLost =>
      'No answer came back. Your choice will be sent again unchanged.';

  @override
  String get ordersResolutionRefundAmount => 'Refund amount';

  @override
  String get ordersResolutionNotCharged => 'Nothing was charged';

  @override
  String get ordersResolutionSumPaid =>
      'What you paid for this order. The payment provider confirms the exact amount.';

  @override
  String get ordersResolutionSumBackend =>
      'This amount is refunded in full. An operator processes the refund manually.';

  @override
  String get ordersResolutionRefundNone =>
      'Nothing has been charged for this order yet, so there\'s nothing to return.';

  @override
  String get ordersResolutionRefundSteps => 'Refund steps';

  @override
  String get ordersResolutionStepRequested => 'Request received';

  @override
  String get ordersResolutionStepProcessing => 'Being processed';

  @override
  String get ordersResolutionStepRefunded => 'Refunded';

  @override
  String get ordersResolutionStepRejected => 'Rejected';

  @override
  String get ordersResolutionRefundWait =>
      'An operator processes the refund manually. Its status updates here by itself.';

  @override
  String get ordersResolutionManualText =>
      'An operator will refund you by hand. The status will update here.';

  @override
  String get ordersResolutionRefundDone =>
      'The money was refunded in full. It may take a little while to show on your card, depending on your bank.';

  @override
  String get ordersResolutionRefundRejected =>
      'The refund didn\'t go through. An operator will contact you to sort it out.';

  @override
  String ordersResolutionUpdated(String time) {
    return 'Updated $time';
  }

  @override
  String get ordersResolutionReassignSteps => 'New specialist steps';

  @override
  String get ordersResolutionRstepChosen => 'Choice received';

  @override
  String get ordersResolutionRstepSearching => 'Being arranged';

  @override
  String ordersResolutionRstepFound(String name) {
    return '$name assigned';
  }

  @override
  String get ordersResolutionRstepContinue => 'Work continues';

  @override
  String get ordersResolutionReassignWait =>
      'A Tezkor Himoya operator is reviewing your request. You\'ll see news here and in a notification.';

  @override
  String get ordersResolutionReassignGoing =>
      'A new specialist is assigned. The order carries on as usual.';

  @override
  String get ordersResolutionClosedOrder => 'Order closed';

  @override
  String get ordersResolutionClosedChatRead => 'Chat is read-only';

  @override
  String get ordersResolutionClosedChatOpen => 'Chat history is kept';

  @override
  String get ordersResolutionClosedChat => 'Chat closed';

  @override
  String get ordersResolutionClosedCalls => 'Calls switched off';

  @override
  String get ordersResolutionClosedServices =>
      'Services for this order stopped';

  @override
  String get ordersDetailTitle => 'Order';

  @override
  String get ordersPayMethod => 'Payment method';

  @override
  String get ordersPayAmount => 'Amount to pay';

  @override
  String get ordersEmptyTitle => 'No applications yet';

  @override
  String get ordersEmptyCta => 'Browse services';

  @override
  String get ordersCase => 'CASE';

  @override
  String get ordersCaseAssigning => 'Being assigned';

  @override
  String get ordersRowSpecialist => 'Specialist';

  @override
  String get ordersRowDetails => 'Order details';

  @override
  String get ordersRowPayment => 'Payment';

  @override
  String get ordersRowHistory => 'Order history';

  @override
  String ordersCreatedAt(String date) {
    return 'Ordered: $date';
  }

  @override
  String get ordersHistoryCreated => 'Order placed';

  @override
  String get ordersHistoryStarted => 'Work started';

  @override
  String get ordersHistoryResultLater => 'The result will appear here';

  @override
  String get ordersRequestShort =>
      'Tezkor Himoya picks the best-suited specialist';

  @override
  String get ordersAwaitingShort => 'The chat opens once they accept';

  @override
  String get ordersPayWaitShort => 'Refresh or contact support';

  @override
  String get ordersPayCheckingOld => 'Checking the payment status';

  @override
  String get ordersPayNowTitle => 'Complete the payment';

  @override
  String get ordersChooseTitle => 'How shall we continue?';

  @override
  String get ordersChooseShort => 'The specialist couldn\'t take the order';

  @override
  String get ordersChoose => 'Choose';

  @override
  String get ordersResolvingShort => 'A Tezkor Himoya operator is on it';

  @override
  String get ordersStartWaitShort => 'The deadline starts once the work begins';

  @override
  String get ordersPausedShort => 'Until the extra payment is confirmed';

  @override
  String ordersRateLeft(String time) {
    return 'Rate · $time left';
  }

  @override
  String ordersDueDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String ordersDueHours(int n) {
    return '$n h';
  }

  @override
  String ordersDueMinutes(int n) {
    return '$n min';
  }

  @override
  String get ordersPayFailedShort => 'The payment failed';

  @override
  String get ordersCancelProblemLead =>
      'Changed your mind? You can cancel the order.';

  @override
  String get ordersOptional => 'Optional';

  @override
  String get ordersReviewReasonHint => 'Describe in detail what happened';

  @override
  String get ordersSpeedWithin15Min => 'Within 15 minutes';

  @override
  String get ordersSpeedWithin1Hour => 'Within an hour';

  @override
  String get ordersSpeedToday => 'Today';

  @override
  String get ordersSpeedTomorrow => 'Tomorrow';

  @override
  String get ordersCallAudio => 'Audio call';

  @override
  String get ordersCallVideo => 'Video call';

  @override
  String get ordersCallAudioShort => 'Audio';

  @override
  String get ordersCallVideoShort => 'Video';

  @override
  String get ordersCallPeer => 'Specialist';

  @override
  String get ordersCallFailed => 'Could not start the call. Please try again.';

  @override
  String get ordersCallUnavailable =>
      'Calls aren\'t available for this order yet. Write in the chat and the specialist will reply.';

  @override
  String get ordersCallEndCurrentTitle => 'The current call will end';

  @override
  String get ordersCallEndCurrentText =>
      'Only one call can run at a time. If you call the specialist, the ongoing conversation will end.';

  @override
  String get ordersCallEndCurrentConfirm => 'End and call';

  @override
  String get ordersTimelineTitle => 'Progress';

  @override
  String get ordersBadgePaid => 'Payment protected';

  @override
  String get ordersBadgeChat => 'Secure chat';

  @override
  String get ordersPriceLabel => 'Service price';

  @override
  String get ordersPriceUnpaid => 'Not paid yet';

  @override
  String get ordersTimelineEstimated => 'estimated';

  @override
  String get ordersTimelineWaiting => 'Pending';

  @override
  String get ordersCallRound => 'Call';

  @override
  String get ordersCallChoose => 'How do you want to call?';

  @override
  String get ordersSearchHints =>
      'Application number or service name\nNumber or service\nSearch';

  @override
  String get ordersSearchEmpty => 'No such application found';

  @override
  String get ordersFilterTitle => 'Which applications to show';

  @override
  String get ordersSpecialistPending => 'Finding a specialist';

  @override
  String get ordersPillRequest => 'Under review';

  @override
  String get ordersPillPay => 'Awaiting payment';

  @override
  String get ordersPillPaid => 'Paid';

  @override
  String get ordersPillPayCheck => 'Checking payment';

  @override
  String get ordersPillAwaiting => 'Awaiting specialist';

  @override
  String get ordersPillChoose => 'Your choice needed';

  @override
  String get ordersPillResolving => 'Being resolved';

  @override
  String get ordersPillStarting => 'Starting soon';

  @override
  String get ordersPillWorking => 'In progress';

  @override
  String get ordersPillPaused => 'Paused';

  @override
  String get ordersPillOverdue => 'Overdue';

  @override
  String get ordersPillResult => 'Result ready';

  @override
  String get ordersPillReview => 'Under review';

  @override
  String get ordersPillRate => 'Rate it';

  @override
  String get ordersPillDone => 'Completed';

  @override
  String get ordersPillCancelled => 'Cancelled';

  @override
  String get ordersPillRefunding => 'Refund in progress';

  @override
  String get ordersPillRefunded => 'Refunded';

  @override
  String get ordersLeadHandover => 'Passed to a new specialist';

  @override
  String get organizationTitle => 'Organization';

  @override
  String get organizationListTitle => 'My organization';

  @override
  String get organizationLead =>
      'Manage your advocate organization and its members.';

  @override
  String get organizationCreate => 'New organization';

  @override
  String get organizationEmpty => 'No organization yet';

  @override
  String get organizationEmptyText => 'Create one to add members and staff.';

  @override
  String get organizationName => 'Name';

  @override
  String get organizationNameRequired => 'Enter the organization\'s name';

  @override
  String get organizationType => 'Type';

  @override
  String get organizationTypeAdvocates => 'Law firm';

  @override
  String get organizationPhone => 'Phone';

  @override
  String get organizationInn => 'INN';

  @override
  String get organizationRegion => 'Region';

  @override
  String get organizationAddress => 'Address';

  @override
  String get organizationOptional => 'optional';

  @override
  String get organizationCreated => 'Organization created';

  @override
  String get organizationCreateFailed => 'Couldn\'t create the organization';

  @override
  String get organizationStatusPending => 'Under review';

  @override
  String get organizationStatusVerified => 'Verified';

  @override
  String get organizationStatusRejected => 'Rejected';

  @override
  String get organizationStatusActive => 'Active';

  @override
  String get organizationStatusInactive => 'Inactive';

  @override
  String get organizationStatusSuspended => 'Suspended';

  @override
  String get organizationStatusOwner => 'Owner';

  @override
  String get organizationStatusMember => 'Member';

  @override
  String get organizationStatusAdmin => 'Administrator';

  @override
  String get organizationManage => 'Dashboard';

  @override
  String get organizationMembers => 'Members';

  @override
  String organizationSumMembers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count members',
      one: '$count member',
    );
    return '$_temp0';
  }

  @override
  String organizationSumVerified(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count verified',
    );
    return '$_temp0';
  }

  @override
  String organizationSumOrders(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count active orders',
      one: '$count active order',
    );
    return '$_temp0';
  }

  @override
  String organizationSumCases(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cases',
      one: '$count case',
    );
    return '$_temp0';
  }

  @override
  String organizationSumUrgent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count urgent',
    );
    return '$_temp0';
  }

  @override
  String get organizationWorkload => 'Member workload';

  @override
  String get organizationMembersHint =>
      'Tap a member to open their services and workload.';

  @override
  String get organizationNoMembers => 'The organization has no members yet.';

  @override
  String get organizationActiveTitle => 'Active work';

  @override
  String get organizationTabOrders => 'Orders';

  @override
  String get organizationTabCases => 'Cases';

  @override
  String get organizationTabUrgent => 'Urgent';

  @override
  String get organizationNoWorks => 'No active work here.';

  @override
  String get organizationVerApproved => 'Verified';

  @override
  String get organizationVerPending => 'Awaiting verification';

  @override
  String get organizationVerRejected => 'Rejected';

  @override
  String get organizationTypeAdvokat => 'Advocate';

  @override
  String get organizationTypeYurist => 'Lawyer';

  @override
  String get organizationUnrated => 'Not rated yet';

  @override
  String organizationMemberLoad(int orders, int cases, int urgent) {
    return '$orders orders · $cases cases · $urgent urgent';
  }

  @override
  String get organizationKindOrder => 'Order';

  @override
  String get organizationKindCase => 'Case';

  @override
  String get organizationKindUrgent => 'Urgent request';

  @override
  String get organizationKindDocument => 'Document request';

  @override
  String get organizationWorkPending => 'Pending';

  @override
  String get organizationWorkPendingPayment => 'Awaiting payment';

  @override
  String get organizationWorkInProgress => 'In progress';

  @override
  String get organizationWorkPaid => 'Paid';

  @override
  String get organizationWorkActive => 'Active';

  @override
  String get organizationWorkCompleted => 'Completed';

  @override
  String get organizationWorkCancelled => 'Cancelled';

  @override
  String get organizationWorkClaimed => 'Claimed';

  @override
  String get organizationWorkOpen => 'Open';

  @override
  String get organizationWorkUntitled => 'Work item';

  @override
  String get organizationDetailId => 'Number';

  @override
  String get organizationDetailKind => 'Type';

  @override
  String get organizationDetailStatus => 'Status';

  @override
  String get organizationDetailMember => 'Assignee';

  @override
  String get organizationDetailClient => 'Client';

  @override
  String get organizationDetailAmount => 'Amount';

  @override
  String get organizationDetailCreated => 'Created';

  @override
  String get organizationDetailUpdated => 'Updated';

  @override
  String get organizationFilterMember => 'Member';

  @override
  String get organizationFilterStatus => 'Status';

  @override
  String get organizationAllMembers => 'All members';

  @override
  String get organizationAllStatuses => 'All statuses';

  @override
  String organizationTotal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Total: $count',
    );
    return '$_temp0';
  }

  @override
  String get organizationAddMember => 'Add a member';

  @override
  String get organizationAddSearch => 'Name or phone';

  @override
  String get organizationAddPickTitle => 'Who are you adding?';

  @override
  String get organizationAddChange => 'Choose someone else';

  @override
  String get organizationAddRole => 'Position';

  @override
  String get organizationAddRoleHint => 'e.g. Senior lawyer';

  @override
  String get organizationAddDone => 'Member added';

  @override
  String get organizationAddFailed => 'Member not added';

  @override
  String get organizationAddEmpty => 'Nobody found';

  @override
  String get organizationAddPickRequired => 'Choose who to add';

  @override
  String get organizationAddDenied =>
      'You can\'t add members to this organization.';

  @override
  String get organizationNotOwnerNote =>
      'You don\'t own this organization. Only the member list is shown.';

  @override
  String get organizationMemberKicker => 'Organization member';

  @override
  String get organizationTabServices => 'Services';

  @override
  String get organizationTabWorkload => 'Workload';

  @override
  String get organizationMemberNotFound => 'Member not found';

  @override
  String get organizationMemberNotFoundText =>
      'This specialist isn\'t a member of your organization.';

  @override
  String get organizationServicesLead =>
      'You manage the member\'s services: price, status and removal. The member accepts the rules personally.';

  @override
  String get organizationInviteTitle => 'Organization invitation';

  @override
  String get organizationInviteText => 'A law firm has invited you to join.';

  @override
  String organizationInviteTextNamed(String name) {
    return '“$name” has invited you to join.';
  }

  @override
  String organizationInviteRole(String title) {
    return 'Position: $title';
  }

  @override
  String get organizationInviteAccept => 'Accept';

  @override
  String get organizationInviteDecline => 'Decline';

  @override
  String get organizationInviteDeclineTitle => 'Decline the invitation?';

  @override
  String get organizationInviteDeclineText =>
      'The organization can invite you again.';

  @override
  String get organizationInviteAccepted => 'You have joined the organization';

  @override
  String get organizationInviteDeclined => 'Invitation declined';

  @override
  String get paymentsTitle => 'Plans';

  @override
  String get paymentsAiRules =>
      'If you upgrade, the new plan works right away and you only pay the difference for the days left.\nIf you downgrade, the change happens at the end of the current period.\nEven on a 6- or 12-month plan, your requests and analyses renew every 30 days.';

  @override
  String get paymentsOtherTitle => 'Other plans';

  @override
  String get paymentsOtherSubtitle =>
      'Every other subscription on the platform.';

  @override
  String get paymentsPersonalSos =>
      'The Personal Lawyer plan also unlocks emergency help. Tap the button and a duty lawyer will contact you.';

  @override
  String get paymentsPersonalEmpty => 'There are no Personal Lawyer plans yet.';

  @override
  String get paymentsTerm => 'Term';

  @override
  String get paymentsTerm1 => '1 mo';

  @override
  String get paymentsTerm6 => '6 mo';

  @override
  String get paymentsTerm12 => '1 yr';

  @override
  String get paymentsUpfront => 'Pay the year up front';

  @override
  String paymentsPerMonth(String amount) {
    return '$amount / month';
  }

  @override
  String paymentsTotalNote(int months, String total) {
    return '$total for $months mo';
  }

  @override
  String get paymentsFree => 'Free';

  @override
  String get paymentsCurrent => 'Current tariff';

  @override
  String get paymentsRecommended => 'Recommended';

  @override
  String get paymentsChoose => 'Choose tariff';

  @override
  String paymentsPromoNote(String title, String amount, String was) {
    return '$title: $amount (instead of $was)';
  }

  @override
  String get paymentsPromoTitle => 'Promotion';

  @override
  String paymentsPromoUntil(String date) {
    return 'Valid until $date';
  }

  @override
  String get paymentsEmptyTitle => 'No plans yet';

  @override
  String get paymentsMyPlan => 'My plan';

  @override
  String get paymentsNoPlan => 'No active tariff';

  @override
  String get paymentsNoPlanHint => 'No tariff is currently linked.';

  @override
  String get paymentsMyPlanError => 'Couldn\'t load your current plan.';

  @override
  String get paymentsRenewTitle => 'Renewal';

  @override
  String get paymentsRenewOn => 'Renews automatically';

  @override
  String get paymentsRenewOff => 'Renewal is turned off';

  @override
  String paymentsRenewNextOn(String date) {
    return 'Next charge on $date. Cancel any time and keep the paid period.';
  }

  @override
  String get paymentsRenewNext => 'Cancel any time and keep the paid period.';

  @override
  String paymentsRenewEndsOn(String date) {
    return 'Your plan ends on $date and won\'t be charged again.';
  }

  @override
  String get paymentsRenewEnds =>
      'Your plan ends after the paid period and won\'t be charged again.';

  @override
  String get paymentsCancelButton => 'Cancel subscription';

  @override
  String get paymentsCancelTitle => 'Cancel the subscription?';

  @override
  String paymentsCancelTextUntil(String date) {
    return 'Auto-renewal turns off. Your plan stays active until $date, and nothing more is charged.';
  }

  @override
  String get paymentsCancelText =>
      'Auto-renewal turns off. Your plan stays active until the end of the paid period, and nothing more is charged.';

  @override
  String get paymentsCancelConfirm => 'Cancel subscription';

  @override
  String get paymentsCancelKeep => 'Keep subscription';

  @override
  String paymentsCancelDoneUntil(String date) {
    return 'Subscription cancelled: it won\'t renew. Your plan stays active until $date.';
  }

  @override
  String get paymentsCancelDone =>
      'Subscription cancelled: it won\'t renew. Your plan stays active until the end of the paid period.';

  @override
  String get paymentsUsageUnavailable => 'Unavailable';

  @override
  String get paymentsUsageUnlimited => 'Unlimited';

  @override
  String get paymentsUsageLimited => 'Limited';

  @override
  String paymentsUsageUsed(int used, int limit) {
    return '$used of $limit used';
  }

  @override
  String paymentsUsageRemaining(int count) {
    return '$count left';
  }

  @override
  String get paymentsResetsEvery30 => 'Resets every 30 days';

  @override
  String paymentsResetsNext(String date) {
    return 'Resets every 30 days · next on $date';
  }

  @override
  String get paymentsFeatureOther => 'Another feature';

  @override
  String get paymentsFeatureAiRequests => 'AI requests';

  @override
  String get paymentsFeatureDocAnalysis => 'Document analysis';

  @override
  String get paymentsFeatureHistoryDays => 'History retention';

  @override
  String get paymentsFeatureExport => 'Export';

  @override
  String get paymentsFeatureCaseLawSearch => 'Case-law search';

  @override
  String get paymentsFeatureManualDocumentTemplates => 'Document templates';

  @override
  String get paymentsFeatureTemplateDownload => 'Template download';

  @override
  String get paymentsFeatureManualDocumentFill =>
      'Document filling with an advocate';

  @override
  String get paymentsFeatureManualDocuments => 'Hand-prepared documents';

  @override
  String get paymentsHistoryTitle => 'Billing history';

  @override
  String get paymentsHistoryEmpty => 'No billing history';

  @override
  String get paymentsHistoryEmptyText => 'Your invoices will appear here.';

  @override
  String get paymentsStatusPaid => 'Paid';

  @override
  String get paymentsStatusPending => 'Pending';

  @override
  String get paymentsStatusFailed => 'Failed';

  @override
  String get paymentsStatusCancelled => 'Cancelled';

  @override
  String get paymentsStatusRefunded => 'Refunded';

  @override
  String get paymentsStatusPartiallyRefunded => 'Partially refunded';

  @override
  String get paymentsStatusLapsed => 'Expired';

  @override
  String get paymentsCheckoutTitle => 'Check before you pay';

  @override
  String get paymentsTermsPlan => 'Tariff';

  @override
  String get paymentsTermsPeriod => 'Period';

  @override
  String get paymentsPeriodMonthly => 'Monthly';

  @override
  String get paymentsPeriodSixMonth => '6 months';

  @override
  String get paymentsPeriodYearly => 'Yearly';

  @override
  String get paymentsPeriodPrepaidYearly => 'Yearly (prepaid)';

  @override
  String get paymentsPayNow => 'To pay now';

  @override
  String get paymentsNoFees =>
      'This is the full amount: Tezkor Himoya adds no fees or charges on top of it.';

  @override
  String paymentsPromoRenew(String amount) {
    return 'The promotional price is for the first period only. Later periods: $amount.';
  }

  @override
  String get paymentsRenewLabel => 'Renew automatically';

  @override
  String paymentsEvery(int months) {
    String _temp0 = intl.Intl.pluralLogic(
      months,
      locale: localeName,
      other: 'every $months months',
      one: 'every month',
    );
    return '$_temp0';
  }

  @override
  String paymentsRenewOnText(String every, String amount) {
    return 'The plan renews automatically $every for $amount until you turn it off. You can turn it off with one button in My plan. The period you paid for stays.';
  }

  @override
  String paymentsRenewOffText(int months) {
    String _temp0 = intl.Intl.pluralLogic(
      months,
      locale: localeName,
      other: '$months months',
      one: '1 month',
    );
    return 'No auto-renewal: the tariff ends after $_temp0 and nothing more is charged.';
  }

  @override
  String get paymentsReadFirst => 'Before you pay, read:';

  @override
  String get paymentsRefundRules => 'Payment and refund rules';

  @override
  String get paymentsTermsOfUse => 'Terms of use';

  @override
  String paymentsPay(String amount) {
    return 'Pay $amount';
  }

  @override
  String get paymentsFreePlan => 'This plan is free.';

  @override
  String get paymentsInvoiceTitle => 'Payment created';

  @override
  String get paymentsInvoiceAmount => 'Amount';

  @override
  String get paymentsInvoiceStatus => 'Status';

  @override
  String get paymentsWaitingTitle => 'Confirming your payment…';

  @override
  String get paymentsWaitingText =>
      'The plan activates as soon as the provider confirms the payment. This usually takes a few seconds.';

  @override
  String get paymentsPaidTitle => 'Payment confirmed';

  @override
  String get paymentsPaidText => 'Your plan is on. You can use it right away.';

  @override
  String get paymentsFailedTitle => 'The payment didn\'t go through';

  @override
  String get paymentsFailedText =>
      'No money was taken. Try again with another card.';

  @override
  String get paymentsGoneTitle => 'Payment not found';

  @override
  String get paymentsGoneText =>
      'This payment no longer exists. Try again from the plans page.';

  @override
  String get paymentsBackToPlans => 'Back to plans';

  @override
  String get paymentsTgPeriodRefused =>
      'This plan isn\'t sold for the period you chose. Pick one of the available periods.';

  @override
  String get paymentsMethodTitle => 'Payment method';

  @override
  String get paymentsMethodOnline => 'The payment page opens in your browser';

  @override
  String get paymentsFamilyLabel => 'Plan type';

  @override
  String get paymentsFamilyPersonal => 'Personal lawyer';

  @override
  String get paymentsFamilyAi => 'TH AI';

  @override
  String get paymentsShowcaseLabel => 'What the plan includes';

  @override
  String paymentsShowcasePage(int index, int count) {
    return '$index of $count';
  }

  @override
  String get paymentsCapSosTitle => 'Emergency help in one tap';

  @override
  String get paymentsCapSosText =>
      'Detained, summoned by the police or facing a search? You\'re connected to the duty lawyer right away.';

  @override
  String get paymentsCapConsultTitle => 'Unlimited lawyer consultations';

  @override
  String get paymentsCapConsultText =>
      'As many 30-minute consultations on new matters as you need.';

  @override
  String get paymentsCapReviewTitle => 'A lawyer reviews your documents';

  @override
  String get paymentsCapReviewText =>
      'Contracts and key documents: up to 10 pages in Standard, up to 25 in Premium.';

  @override
  String get paymentsCapTemplatesTitle => '200+ ready document templates';

  @override
  String get paymentsCapTemplatesText =>
      'Fill in and download applications, contracts and claims.';

  @override
  String get paymentsCapFamilyTitle => 'Your family is covered too';

  @override
  String get paymentsCapFamilyText =>
      'Standard covers your spouse. Premium also covers your parents and dependent children.';

  @override
  String get paymentsCapAiTitle => 'TH AI answers any time';

  @override
  String get paymentsCapAiText =>
      'Describe your situation in plain words. The answer is based on the laws of Uzbekistan.';

  @override
  String get paymentsCapAiAnswerTitle => 'Answers that cite the law';

  @override
  String get paymentsCapAiAnswerText =>
      'Answers show the relevant articles and sources.';

  @override
  String get paymentsCapAiTemplatesTitle =>
      'Premium: templates and PDF/DOCX export';

  @override
  String get paymentsCapAiTemplatesText =>
      'Fill in ready document templates and download the file.';

  @override
  String paymentsIncludesTitle(String plan) {
    return 'What\'s included in $plan';
  }

  @override
  String get paymentsManage => 'Manage plan';

  @override
  String paymentsNextCharge(String date) {
    return 'Next payment · $date';
  }

  @override
  String paymentsActiveUntil(String date) {
    return 'Active until $date';
  }

  @override
  String get paymentsFreeNoPay => 'No payment needed';

  @override
  String paymentsCurrentPlanLine(String plan) {
    return 'Your plan: $plan';
  }

  @override
  String paymentsContractVersion(int n) {
    return 'Version $n';
  }

  @override
  String get paymentsContractFixed =>
      'Your terms are fixed for this period: even if the tariff changes later, they stay the same until renewal.';

  @override
  String get paymentsContractChangedTitle => 'The plan\'s terms have changed';

  @override
  String get paymentsContractChangedText =>
      'New terms apply from your next payment. Please confirm you accept them to continue.';

  @override
  String get paymentsContractNextTerms => 'New terms';

  @override
  String paymentsContractNextVersion(int n) {
    return 'New terms (version $n)';
  }

  @override
  String paymentsContractPriceOf(String period) {
    return 'Price · $period';
  }

  @override
  String get paymentsContractPrice => 'Price';

  @override
  String get paymentsContractConsent => 'I accept the new terms';

  @override
  String get paymentsContractConsentDone =>
      'Thank you! The new terms start next period.';

  @override
  String get paymentsContractConsentFailed =>
      'Couldn\'t send your consent. Please try again.';

  @override
  String get paymentsContractStop => 'Don\'t renew';

  @override
  String get paymentsContractStopDone =>
      'Auto-renewal is off: your plan keeps its current terms until the end of this period.';

  @override
  String get paymentsContractStopFailed =>
      'Couldn\'t change that. Please try again.';

  @override
  String get paymentsContractAgreed =>
      'You have accepted the new terms; they start at your next renewal.';

  @override
  String paymentsContractAgreedOn(String date) {
    return 'You accepted the new terms on $date; they start at your next renewal.';
  }

  @override
  String get paymentsContractTermUnavailable => 'Not available';

  @override
  String get paymentsContractTermUnlimited => 'Unlimited';

  @override
  String get paymentsContractTermLimited => 'Limited';

  @override
  String paymentsContractTermLimitedN(String period, int n) {
    return '$n $period';
  }

  @override
  String get paymentsContractPerDay => 'a day';

  @override
  String get paymentsContractPerWeek => 'a week';

  @override
  String get paymentsContractPerMonth => 'a month';

  @override
  String get paymentsContractPerBilling => 'per billing period';

  @override
  String get paymentsContractPerYear => 'a year';

  @override
  String get paymentsContractPer30Days => 'per 30 days';

  @override
  String get paymentsContractPerOther => 'per period';

  @override
  String get paymentsAutopayTitle => 'Auto-pay';

  @override
  String get paymentsAutopaySub =>
      'The plan fee is charged to your linked card every month. That way your plan never lapses.';

  @override
  String get paymentsAutopayCurrent => 'Current tariff';

  @override
  String get paymentsAutopayNone => 'No active tariff';

  @override
  String get paymentsAutopayNoneHint => 'No tariff is currently linked.';

  @override
  String get paymentsAutopayNext => 'Next charge date';

  @override
  String get paymentsAutopayNextEmpty => 'Shown once a tariff is linked.';

  @override
  String get paymentsAutopayCard => 'Linked card';

  @override
  String get paymentsAutopayNoCard => 'No card linked';

  @override
  String get paymentsAutopayNoCardHint => 'Add a card for payments.';

  @override
  String get paymentsAutopayToggle => 'Charge monthly automatically';

  @override
  String get paymentsAutopayOn => 'On';

  @override
  String get paymentsAutopayOff => 'Off';

  @override
  String get paymentsAutopayNoSubscription =>
      'Auto-pay is turned on at checkout when you choose a tariff.';

  @override
  String get paymentsAutopayBind => 'Link a card';

  @override
  String get paymentsAutopaySafe =>
      'No money is charged here. Only the setting is saved, and the full card number is never stored.';

  @override
  String get paymentsAutopaySaved => 'Setting saved.';

  @override
  String get paymentsAutopaySaveError => 'Couldn\'t save the setting.';

  @override
  String get paymentsAutopayCardsError => 'Couldn\'t load your cards.';

  @override
  String get paymentsBindTitle => 'Link a card';

  @override
  String get paymentsBindNote =>
      'The card is saved in your profile: only its type, last 4 digits and expiry. The full number and CVV are never asked, and nothing is charged.';

  @override
  String get paymentsBindBrand => 'Card type';

  @override
  String get paymentsBindLast4 => 'Last 4 digits';

  @override
  String get paymentsBindLast4Invalid => 'Enter the last 4 digits of the card';

  @override
  String get paymentsBindExpires => 'Expiry date (optional)';

  @override
  String get paymentsBindExpiresFormat => 'Enter the expiry as MM/YY';

  @override
  String get paymentsBindExpiresPast => 'This card has expired';

  @override
  String get paymentsBindSave => 'Save';

  @override
  String get paymentsBindSaved => 'Card linked';

  @override
  String get paymentsBindFailed => 'Couldn\'t save the card. Please try again.';

  @override
  String get paymentsBindLast4Hint => 'The last 4 digits of your card';

  @override
  String get paymentsActivatedTitle => 'Your plan is active';

  @override
  String get paymentsActivatedText =>
      'No payment was needed. You can use your plan right away.';

  @override
  String get paymentsInvoiceMissing =>
      'The payment wasn\'t created. Try again or contact support.';

  @override
  String paymentsProviderOff(String name) {
    return 'Paying with $name isn\'t working right now.';
  }

  @override
  String get paymentsProviderOffAny =>
      'The payment system isn\'t working right now.';

  @override
  String get paymentsProviderOffOther => 'You can pay another way.';

  @override
  String get paymentsProviderOffHelp =>
      'Try again a bit later or contact support.';

  @override
  String paymentsPayVia(String name) {
    return 'Pay with $name';
  }

  @override
  String get paymentsFamilyCovered =>
      'You\'re on this plan as a family member. The plan owner manages it.';

  @override
  String paymentsFamilyCoveredUntil(String date) {
    return 'The plan is valid until $date.';
  }

  @override
  String get paymentsFeatureSosMinutes => 'Emergency help minutes';

  @override
  String paymentsMinutesUsage(int used, int limit) {
    return '$used of $limit min used';
  }

  @override
  String get profileTitle => 'Profile';

  @override
  String get profilePhotoUpdated => 'Profile photo updated.';

  @override
  String get profileMyId => 'My ID';

  @override
  String get profileEmailMissing => 'No email added';

  @override
  String get profileNotSet => 'Not set';

  @override
  String get profileLoadError => 'Couldn\'t load your profile';

  @override
  String get profileMenuPersonal => 'Personal info';

  @override
  String get profileMenuLanguage => 'Language and theme';

  @override
  String get profileMenuOtpChannel => 'Verification codes';

  @override
  String get profileMenuSessions => 'Active devices';

  @override
  String get profileMenuNotifications => 'Notification preferences';

  @override
  String get profileMenuLegal => 'Legal documents';

  @override
  String get profileMenuPlans => 'Plans';

  @override
  String get profileMenuOrders => 'My service orders';

  @override
  String get profileMenuDocumentRequests => 'My legal documents';

  @override
  String get profileMenuUrgentRequests => 'My urgent advocate requests';

  @override
  String get profileMenuFamily => 'Family members';

  @override
  String get profileMenuCards => 'Payment methods';

  @override
  String get profileMenuReferrals => 'Refer a friend';

  @override
  String get profileMenuReviews => 'Ratings & reviews';

  @override
  String get profileTfaOff => 'Off';

  @override
  String get profileSignOut => 'Log out';

  @override
  String get profileSignOutTitle => 'Log out of your account?';

  @override
  String get profileSignOutText =>
      'You\'ll need your phone number and password to sign in again.';

  @override
  String get profileStatusExpired => 'Expired';

  @override
  String get profileDataDownloadTitle => 'Download my data';

  @override
  String get profileEditTitle => 'Edit profile';

  @override
  String get profileName => 'Name';

  @override
  String get profileNamePh => 'Your name';

  @override
  String get profileEmail => 'Email';

  @override
  String get profileEmailPh => 'you@email.com';

  @override
  String get profilePhone => 'Phone';

  @override
  String get profilePhotoHint => 'JPG or PNG, up to 512×512';

  @override
  String get profilePhotoRemove => 'Remove photo';

  @override
  String get profilePhotoFailed =>
      'Couldn\'t read the photo. Choose another one.';

  @override
  String get profileNameShort => 'Enter at least 2 letters';

  @override
  String get profileEmailInvalid => 'Invalid email, for example name@mail.uz';

  @override
  String get profileSaved => 'Saved.';

  @override
  String get profileSaveFailed => 'Couldn\'t save';

  @override
  String get profileRemoveFailed => 'Couldn\'t remove';

  @override
  String get profileLanguageSection => 'App language';

  @override
  String get profileThemeSection => 'Theme';

  @override
  String get profileThemeSystem => 'Device';

  @override
  String get profileThemeLight => 'Light';

  @override
  String get profileThemeDark => 'Dark';

  @override
  String get profileTfaTitle => 'Two-factor authentication (2FA)';

  @override
  String get profileTfaDesc =>
      'On each sign-in a code comes through the method you chose: Telegram bot, SMS, Telegram Verification Codes or an authenticator app. This keeps your account safer.';

  @override
  String get profileTfaEnabledBadge => 'Enabled';

  @override
  String get profileTfaCurrentMethod => 'Current method';

  @override
  String get profileTfaMethodTotp => 'Authenticator app';

  @override
  String get profileTfaMethodTotpText =>
      'The code refreshes every 30 seconds in your Authenticator app (Google/Microsoft Authenticator).';

  @override
  String get profileTfaMethodCode => 'One-time code';

  @override
  String get profileTfaMethodCodeText =>
      'A 6-digit code is sent at every sign-in through the method chosen under “Verification codes”.';

  @override
  String get profileTfaMandatory =>
      'Two-factor authentication is required for your role. It can\'t be turned off.';

  @override
  String get profileTfaMandatoryEnable =>
      'Two-factor protection is required for your role. Turn it on now with an authenticator app or a one-time code.';

  @override
  String get profileTfaSwitchToTotp => 'Switch to authenticator app';

  @override
  String get profileTfaDisable => 'Disable';

  @override
  String get profileTfaDisableTitle => 'Turn off 2FA?';

  @override
  String get profileTfaDisableText =>
      'Only your password will be asked at sign-in.';

  @override
  String get profileTfaEnabled => '2FA enabled.';

  @override
  String get profileTfaDisabled => '2FA disabled.';

  @override
  String get profileTfaErrStart => 'Couldn\'t complete. Please try again.';

  @override
  String get profileTfaErrVerify =>
      'The code is wrong or has expired. Please try again.';

  @override
  String get profileTfaCodeLabel => 'Code sent to you';

  @override
  String get profileTfaTotpSetupTitle => 'Connect authenticator';

  @override
  String get profileTfaScanHint =>
      'Scan the QR in Google Authenticator, Authy, etc., then enter the 6-digit code.';

  @override
  String get profileTfaSecretLabel => 'Or enter the key manually';

  @override
  String get profileTfaTotpCodeLabel => '6-digit code from the app';

  @override
  String get profileTfaOpenInApp => 'Open in authenticator app';

  @override
  String get profileTfaQrUnavailable =>
      'The QR code couldn\'t be shown. Enter the key manually or open it in the app.';

  @override
  String get profileTfaVerify => 'Confirm';

  @override
  String profileOtpExpiresIn(String time) {
    return 'Code expires in $time';
  }

  @override
  String get profileOtpExpired => 'The code has expired. Request a new one.';

  @override
  String profileOtpBlockedFor(String time) {
    return 'You can enter a code again in $time.';
  }

  @override
  String get profileOtpResend => 'Resend code';

  @override
  String profileOtpResendIn(String time) {
    return 'Resend in $time';
  }

  @override
  String get profileOtpResent =>
      'A new code has been sent. The previous code no longer works.';

  @override
  String get profileOtpResendError =>
      'Couldn\'t resend the code. Please try again shortly.';

  @override
  String get profileOtpNewCode => 'Get a new code';

  @override
  String get profileOtpChannelDesc =>
      'Choose how you receive codes for sign-in, 2FA and important actions. A new method turns on only after you confirm a code delivered through it.';

  @override
  String get profileOtpChannelCurrent => 'Current method';

  @override
  String get profileOtpChannelChoose => 'Methods';

  @override
  String get profileOtpChannelCurrentBadge => 'Current';

  @override
  String get profileOtpChannelDefaultBadge => 'Default';

  @override
  String get profileOtpChannelPickOther =>
      'Choose another method to change it.';

  @override
  String get profileOtpChannelSend => 'Send confirmation code';

  @override
  String get profileOtpChannelModalTitle => 'Confirm the new method';

  @override
  String get profileOtpChannelCodeLabel => 'Verification code';

  @override
  String get profileOtpChannelConfirm => 'Confirm';

  @override
  String get profileOtpChannelSuccessTitle => 'Method changed';

  @override
  String profileOtpChannelSuccess(String method) {
    return 'Verification codes will now arrive through $method.';
  }

  @override
  String get profileOtpChannelIncorrect =>
      'Incorrect or expired code. Please try again.';

  @override
  String get profileOtpChannelNotFound =>
      'This verification request doesn\'t exist or was already used. Request a new code.';

  @override
  String get profileOtpChannelInvalid =>
      'This method can\'t be selected. Choose another one.';

  @override
  String get profileOtpChannelSessionExpired =>
      'Your session has expired. Please sign in again.';

  @override
  String get profileOtpChannelError =>
      'Couldn\'t complete the action. Please try again.';

  @override
  String get profileOtpChannelNoOther => 'No other method is available yet.';

  @override
  String profileOtpChannelUnavailable(String method) {
    return 'Couldn\'t send the code through $method. The service is temporarily unavailable. Choose another method or try again shortly.';
  }

  @override
  String get profileOtpChannelOpenBot => 'Open the Telegram bot';

  @override
  String get profileOtpChannelMissing => 'Couldn\'t open this setting.';

  @override
  String get profileOtpMethodTelegramBot => 'Tezkor Himoya Telegram bot';

  @override
  String get profileOtpMethodTelegramBotDesc =>
      'Receive the code from the Tezkor Himoya Verification Codes bot.';

  @override
  String get profileOtpMethodSms => 'SMS';

  @override
  String get profileOtpMethodSmsDesc =>
      'Receive the code as an SMS on this phone number.';

  @override
  String get profileOtpMethodGateway => 'Telegram Verification Codes';

  @override
  String get profileOtpMethodGatewayDesc =>
      'Receive the code through Telegram\'s verification service.';

  @override
  String get profileOtpSentTelegramBot =>
      'The code was sent to the Tezkor Himoya Telegram bot. Open the bot and enter the 6-digit code.';

  @override
  String profileOtpSentSms(String phone) {
    return 'The code was sent by SMS to $phone.';
  }

  @override
  String profileOtpSentGateway(String phone) {
    return 'The code was sent to $phone through Telegram Verification Codes.';
  }

  @override
  String get profileSessionsEmpty => 'No active devices.';

  @override
  String get profileSessionDevice => 'Device';

  @override
  String get profileSessionThisDevice => 'This device';

  @override
  String get profileSessionRevoke => 'Revoke';

  @override
  String get profileSessionRevokeTitle => 'Sign this device out?';

  @override
  String get profileSessionRevokeText =>
      'All sign-ins on that device will be closed.';

  @override
  String get profileSessionRevokeCurrentText =>
      'This is the device you\'re using. Ending it logs you out.';

  @override
  String get profileSessionRevokeFailed => 'Couldn\'t sign the device out';

  @override
  String get profileFamilyAdd => 'Add family member';

  @override
  String get profileFamilyEmpty => 'No family members added';

  @override
  String get profileFamilyEmptyText =>
      'Add family members to share your active plan with them.';

  @override
  String get profileFamilyShareNote =>
      'If you have an active plan, allowed family members can use it.';

  @override
  String get profileFamilyPlanRequired =>
      'You need an active plan first to enable this.';

  @override
  String get profileFamilyShare => 'Allow';

  @override
  String get profileFamilyShared => 'Allowed';

  @override
  String get profileFamilyShareFailed => 'Couldn\'t change access';

  @override
  String get profileFamilyRemoveTitle => 'Remove this family member?';

  @override
  String profileFamilyRemoveText(String name) {
    return '$name will be removed and lose access to your plan.';
  }

  @override
  String get profileFamilyMemberName => 'Full name';

  @override
  String get profileFamilyMemberPhone => 'Phone';

  @override
  String get profileFamilyRelation => 'Relation';

  @override
  String get profileFamilyRelationPh => 'Spouse, child…';

  @override
  String get profileChoosePlan => 'Choose a plan';

  @override
  String get profileCardsAdd => 'Add card';

  @override
  String get profileCardsEmpty => 'No saved cards yet.';

  @override
  String get profileCardsEmptyText => 'Save a card to pay faster.';

  @override
  String get profileCardDefault => 'Default';

  @override
  String get profileCardFallback => 'Card';

  @override
  String get profileCardBrand => 'Card type';

  @override
  String get profileCardLast4 => 'Last 4 digits';

  @override
  String get profileCardLast4Invalid => 'Enter the last 4 digits of the card';

  @override
  String get profileCardExpires => 'Expiry';

  @override
  String get profileCardExpiresFormat =>
      'Enter the expiry as MM/YY, for example 08/28';

  @override
  String get profileCardExpiresPast => 'This card has expired';

  @override
  String get profileCardRemoveTitle => 'Remove this card?';

  @override
  String profileCardRemoveText(String card) {
    return '$card will be removed from your saved cards.';
  }

  @override
  String get profileReferralsBanner => 'Invite your friends to Tezkor Himoya';

  @override
  String get profileReferralsSubtitle =>
      'A bonus for every friend. If 5 or more friends subscribe, get up to 5% off your subscription.';

  @override
  String get profileReferralsCode => 'Your invite code';

  @override
  String get profileReferralsLink => 'Link';

  @override
  String get profileReferralsShare => 'Share';

  @override
  String get profileReferralsShareText =>
      'Get trusted legal help with Tezkor Himoya. Join with my link:';

  @override
  String get profileReferralsShareCopied =>
      'The invite text and link are copied. Send them to a friend.';

  @override
  String get profileReferralsInvited => 'Invited';

  @override
  String get profileReferralsJoined => 'Joined';

  @override
  String get profileReferralsReward => 'Bonus (som)';

  @override
  String get profileReferralsGoalTitle => 'Referral discount';

  @override
  String profileReferralsGoalMeta(int joined, int goal) {
    return '$joined of $goal friends subscribed';
  }

  @override
  String profileReferralsGoalOn(int percent) {
    return '$percent% active';
  }

  @override
  String profileReferralsDiscountActive(int percent) {
    return 'Your $percent% referral discount is active. It\'s applied to your subscription automatically.';
  }

  @override
  String profileReferralsDiscountProgress(int remaining, int percent) {
    return '$remaining more friends with a subscription unlocks a $percent% referral discount.';
  }

  @override
  String get profileReferralsHowTitle => 'How it works';

  @override
  String get profileReferralsHowSub => 'Three steps, and you both get a bonus.';

  @override
  String get profileReferralsStep1 => 'Send your link to friends.';

  @override
  String get profileReferralsStep2 =>
      'They sign up and use their first service.';

  @override
  String get profileReferralsStep3 => 'You both get a bonus.';

  @override
  String get profileReferralsInvitesTitle => 'Your invites';

  @override
  String get profileReferralsEmptyTitle => 'No invites yet';

  @override
  String get profileReferralsEmptyText =>
      'Share your link. The friends you invite will appear here.';

  @override
  String get profileReferralsStatusInvited => 'Invited';

  @override
  String get profileReferralsStatusJoined => 'Joined';

  @override
  String get profileReferralsStatusRewarded => 'Rewarded';

  @override
  String get profileReferralsQrHint => 'Scan it or show it to a friend';

  @override
  String get profileReviewsPendingTitle => 'Cases to review';

  @override
  String get profileReviewsPendingLead => 'Rate your completed cases.';

  @override
  String get profileReviewsRate => 'Rate';

  @override
  String get profileReviewsMineTitle => 'My reviews';

  @override
  String get profileReviewsEmpty =>
      'Nothing to review. Completed cases will appear here.';

  @override
  String get profileReviewsNoPending => 'Nothing to review';

  @override
  String get profileReviewsNoMine => 'Your reviews will appear here.';

  @override
  String get profileReviewsModalTitle => 'Rate the case';

  @override
  String get profileReviewsRatingLabel => 'Your rating';

  @override
  String get profileReviewsCommentLabel => 'Comment';

  @override
  String get profileReviewsCommentPh => 'Tell us about your experience…';

  @override
  String get profileReviewsThanks => 'Thanks for your review!';

  @override
  String get profileReviewsSendFailed => 'Couldn\'t send the rating';

  @override
  String get profileRating1 => 'Very poor';

  @override
  String get profileRating2 => 'Poor';

  @override
  String get profileRating3 => 'Average';

  @override
  String get profileRating4 => 'Good';

  @override
  String get profileRating5 => 'Excellent';

  @override
  String profileRatingStar(int n) {
    return '$n of 5';
  }

  @override
  String profileAppVersion(String version) {
    return 'Version $version';
  }

  @override
  String get profilePlanCurrent => 'Current plan';

  @override
  String profilePlanUntil(String date) {
    return 'until $date';
  }

  @override
  String get profilePhotoChange => 'Change photo';

  @override
  String get profilePhotoAdd => 'Add photo';

  @override
  String get profilePhoneHint =>
      'Your phone number is linked to your account and can\'t be changed.';

  @override
  String get profileCardsSafeNote =>
      'Only the card type, last 4 digits and expiry date are saved. We never ask for the full number or CVV.';

  @override
  String get profileSessionsHint =>
      'If you see a device you don\'t recognise, revoke it right away.';

  @override
  String get profileTfaChooseMethod => 'Choose a method';

  @override
  String get profileTfaRecommended => 'Recommended';

  @override
  String get profileSecuritySignIn => 'Sign-in & devices';

  @override
  String get profileSecurityLogs => 'Account history';

  @override
  String get profileSecurityEventsTitle => 'Login history';

  @override
  String get profileSecurityEventsMenuHint =>
      'When and from which device you signed in';

  @override
  String get profileSecurityEventsLead =>
      'See when and from which device your account was signed in to.';

  @override
  String get profileSecurityEventsEmpty => 'No sign-ins yet';

  @override
  String get profileLogPrivate => 'Only you can see this.';

  @override
  String get profileActivityTitle => 'Account activity';

  @override
  String get profileActivityMenuHint =>
      'Sign-ins, orders, documents and profile changes';

  @override
  String get profileActivityLead =>
      'Sign-ins, orders, documents and profile changes are recorded here.';

  @override
  String get profileActivityEmptyTitle => 'No activity yet';

  @override
  String get profileActivityEmptyText =>
      'Sign-ins, orders, documents and profile changes are recorded here.';

  @override
  String get profileActivitySearchHint => 'Search the log';

  @override
  String get profileActivityClear => 'Clear search';

  @override
  String get profileActivityNoMatch => 'No matching entries';

  @override
  String get profileActivityNoMatchText =>
      'Change the filter or clear the search.';

  @override
  String profileActivityMore(int shown, int total) {
    return 'Showing the latest $shown of $total entries. Narrow it down with search or a filter.';
  }

  @override
  String get profileActivityGroupAll => 'All';

  @override
  String get profileActivityGroupAuth => 'Sign-in';

  @override
  String get profileActivityGroupOrders => 'Orders';

  @override
  String get profileActivityGroupDocuments => 'Documents';

  @override
  String get profileActivityGroupProfile => 'Profile';

  @override
  String get profileActivityGroupOther => 'Other';

  @override
  String get profileLogLogin => 'Sign-in';

  @override
  String get profileLogLogout => 'Sign-out';

  @override
  String get profileLogPayment => 'Payment';

  @override
  String get profileLogSubscription => 'Subscription';

  @override
  String get profileLogGift => 'Gift';

  @override
  String get profileLogDocument => 'Document';

  @override
  String get profileLogChat => 'Chat';

  @override
  String get profileLogSuspiciousLogin => 'Suspicious sign-in (IP changed)';

  @override
  String get profileLogPasswordChanged => 'Password changed';

  @override
  String get profileLogTwoFactorEnabled => '2FA enabled';

  @override
  String get profileLogTwoFactorDisabled => '2FA disabled';

  @override
  String get profileLogNewDeviceLogin => 'Sign-in from a new device';

  @override
  String get profileLogNewIpLogin => 'Sign-in from a new IP address';

  @override
  String get profileLogFailedLogin => 'Failed sign-in attempt';

  @override
  String get profileLogOtpFailed => 'Wrong code entered';

  @override
  String get profileLogSessionRevoked => 'Session ended';

  @override
  String get profileLogPasswordReset => 'Password reset';

  @override
  String get profileLogTelegramLinked => 'Telegram connected';

  @override
  String get profileLogOtpDeliveryChanged => 'Code delivery method changed';

  @override
  String get profileReferralsSellerTitle => 'Invite colleagues';

  @override
  String get profileReferralsSellerBanner =>
      'Invite your colleagues to Tezkor Himoya';

  @override
  String get profileReferralsSellerSubtitle =>
      'The more lawyers you invite who actively work, the lower your platform commission: from 18% down to 13%.';

  @override
  String get profileReferralsSellerShareText =>
      'Tezkor Himoya is a platform for advocates and lawyers. Clients, orders and payments in one place. Join with my link:';

  @override
  String get profileReferralsCommissionTitle => 'Commission ladder';

  @override
  String profileReferralsCommissionNow(int pct) {
    return 'Current commission: $pct%';
  }

  @override
  String profileReferralsCommissionProgress(
    int joined,
    int remaining,
    int pct,
  ) {
    return '$joined colleagues joined. $remaining more and your commission drops to $pct%.';
  }

  @override
  String profileReferralsCommissionMax(int pct) {
    return 'You\'ve unlocked the lowest commission: $pct%.';
  }

  @override
  String get profileReferralsCommissionStart => 'Base';

  @override
  String profileReferralsCommissionAt(int n) {
    return '$n active colleagues';
  }

  @override
  String get profileReferralsCommissionNote =>
      'The platform calculates and applies the commission. This only shows your progress.';

  @override
  String get profileReferralsInvitedColleagues => 'Invited';

  @override
  String get profileReferralsJoinedColleagues => 'Joined';

  @override
  String get profileReferralsRewardRow => 'Reward';

  @override
  String get profileReferralsSellerHowSub =>
      'Three steps: colleagues join and your commission goes down.';

  @override
  String get profileReferralsSellerStep1 => 'Send your link to fellow lawyers.';

  @override
  String get profileReferralsSellerStep2 =>
      'They sign up, get verified and start working.';

  @override
  String get profileReferralsSellerStep3 =>
      'The more active colleagues, the lower your commission.';

  @override
  String get profileReferralsSellerEmptyText =>
      'Share your link. The colleagues you invite will appear here.';

  @override
  String get profileDataDeleteButton => 'Delete account';

  @override
  String get profileDataDeleteText =>
      'See what is deleted and what is kept, then send the request.';

  @override
  String get profilePromoTitle => 'Your own lawyer, 24/7';

  @override
  String get profilePromoText =>
      'An on-duty lawyer, SOS and document checks in one plan.';

  @override
  String get profilePromoAction => 'Choose';

  @override
  String profileSessionLastActive(String time) {
    return 'Last active: $time';
  }

  @override
  String profileLogChanges(int count) {
    return 'Changes · $count';
  }

  @override
  String get profileLogBefore => 'Before';

  @override
  String get profileLogAfter => 'After';

  @override
  String get profileLogEmptyValue => 'empty';

  @override
  String get profileLogYes => 'Yes';

  @override
  String get profileLogNo => 'No';

  @override
  String get profileLogMethodPassword => 'With password';

  @override
  String get profileLogMethodCode => 'With a code';

  @override
  String get profileLogMethodTwoFactor => 'Two-step verification';

  @override
  String get profileLogMethodTelegram => 'Via Telegram';

  @override
  String get profilePanelEdit => 'Edit';

  @override
  String get profilePanelShare => 'Share';

  @override
  String get profilePanelSettings => 'Settings';

  @override
  String profilePanelShareText(String url) {
    return 'My profile on Tezkor Himoya: $url';
  }

  @override
  String get recordingsTitle => 'Meeting recordings';

  @override
  String get recordingsMenu => 'Meeting recordings';

  @override
  String get recordingsEmptyTitle => 'No recordings yet';

  @override
  String get recordingsEmptyText =>
      'During a call, tap the record button at the top.';

  @override
  String get recordingsRecovered => 'Recovered';

  @override
  String get recordingsRecoveredHint =>
      'The app closed while recording. The last seconds may be missing.';

  @override
  String recordingsConsentBy(String names) {
    return 'Consent: $names';
  }

  @override
  String recordingsAllowedBy(String names) {
    return 'Allowed by: $names';
  }

  @override
  String recordingsNotified(String names) {
    return 'Notified: $names';
  }

  @override
  String get recordingsPlay => 'Play';

  @override
  String get recordingsShare => 'Share';

  @override
  String get recordingsDelete => 'Delete';

  @override
  String get recordingsDeleteTitle => 'Delete this recording?';

  @override
  String get recordingsDeleteLead =>
      'It will be removed and can\'t be restored.';

  @override
  String get recordingsDeleteFailed => 'Couldn\'t delete. Try again.';

  @override
  String get recordingsDeleted => 'Recording deleted';

  @override
  String get recordingsNoApp => 'No app can open this file. Use Share.';

  @override
  String get recordingsMissing => 'The recording file wasn\'t found';

  @override
  String get recordingsShareFailed => 'Couldn\'t share';

  @override
  String recordingsTotal(int count, String size) {
    return 'Total: $count · $size';
  }

  @override
  String get recordingsUntitled => 'Meeting';

  @override
  String get recordingsToday => 'Today';

  @override
  String get recordingsYesterday => 'Yesterday';

  @override
  String get recordingsToFiles => 'Upload to My files';

  @override
  String get recordingsToFilesHint =>
      'Put it in a client folder and transcribe it there';

  @override
  String get recordingsPlayerArtist => 'Tezkor Himoya · meeting recording';

  @override
  String get recordingsPlayerBack => 'Back 15 seconds';

  @override
  String get recordingsPlayerForward => 'Forward 15 seconds';

  @override
  String get recordingsPlayerPause => 'Pause';

  @override
  String recordingsPlayerRate(String rate) {
    return 'Speed: $rate';
  }

  @override
  String get recordingsPlayerLockHint =>
      'Keeps playing when the phone is locked. Controls stay on the lock screen.';

  @override
  String get recordingsPlayerFailed => 'Couldn\'t open the recording.';

  @override
  String get recordingsUploading => 'Sending to Tezkor Himoya';

  @override
  String get recordingsUploaded =>
      'Sent to Tezkor Himoya. The transcript will be prepared.';

  @override
  String get recordingsUploadFailed => 'Not sent';

  @override
  String get recordingsUploadTooLarge => 'The recording is too large to send';

  @override
  String get recordingsTranscript => 'View transcript';

  @override
  String get recordingsUploadedClient => 'Sent to the lawyer';

  @override
  String get recordingsUploadTooLong =>
      'The recording is over 4 hours and could not be sent';

  @override
  String get recordingsRejectedConsent =>
      'Consent wasn\'t given, so it couldn\'t be sent';

  @override
  String get recordingsRejectedForbidden => 'You can\'t send this recording';

  @override
  String get recordingsRejectedFile => 'The file wasn\'t accepted';

  @override
  String get recordingsRejected => 'Tezkor Himoya didn\'t accept the recording';

  @override
  String get recordingsOpenInFiles => 'Open in My files';

  @override
  String get recordingsDeleteLeadSent =>
      'It will be removed from your phone. The copy and transcript in My files stay.';

  @override
  String get recordingsDeleteLeadSentClient =>
      'It will be removed from your phone. The copy sent to the lawyer stays.';

  @override
  String get regionsTashkent => 'Tashkent city';

  @override
  String get regionsAndijan => 'Andijan region';

  @override
  String get regionsBukhara => 'Bukhara region';

  @override
  String get regionsFergana => 'Fergana region';

  @override
  String get regionsJizzakh => 'Jizzakh region';

  @override
  String get regionsNamangan => 'Namangan region';

  @override
  String get regionsNavoi => 'Navoi region';

  @override
  String get regionsKashkadarya => 'Kashkadarya region';

  @override
  String get regionsKarakalpakstan => 'Republic of Karakalpakstan';

  @override
  String get regionsSamarkand => 'Samarkand region';

  @override
  String get regionsSyrdarya => 'Syrdarya region';

  @override
  String get regionsSurkhandarya => 'Surkhandarya region';

  @override
  String get regionsTashkentRegion => 'Tashkent region';

  @override
  String get regionsKhorezm => 'Khorezm region';

  @override
  String get regionsShortTashkent => 'Tashkent city';

  @override
  String get regionsShortAndijan => 'Andijan';

  @override
  String get regionsShortBukhara => 'Bukhara';

  @override
  String get regionsShortFergana => 'Fergana';

  @override
  String get regionsShortJizzakh => 'Jizzakh';

  @override
  String get regionsShortNamangan => 'Namangan';

  @override
  String get regionsShortNavoi => 'Navoi';

  @override
  String get regionsShortKashkadarya => 'Kashkadarya';

  @override
  String get regionsShortKarakalpakstan => 'Republic of Karakalpakstan';

  @override
  String get regionsShortSamarkand => 'Samarkand';

  @override
  String get regionsShortSyrdarya => 'Syrdarya';

  @override
  String get regionsShortSurkhandarya => 'Surkhandarya';

  @override
  String get regionsShortTashkentRegion => 'Tashkent region';

  @override
  String get regionsShortKhorezm => 'Khorezm';

  @override
  String get scannerTooltip => 'Scan a document';

  @override
  String get scannerCameraTitle => 'Camera access is off';

  @override
  String get scannerCameraLead =>
      'To scan documents, allow Tezkor Himoya to use the camera in your phone settings.';

  @override
  String get scannerCameraShort =>
      'Camera access is off. Allow it in your phone settings';

  @override
  String get scannerOpenSettings => 'Open settings';

  @override
  String get scannerCameraRestricted =>
      'The camera is restricted on this phone, so scanning isn\'t available';

  @override
  String get scannerUnavailable => 'This phone has no document scanner';

  @override
  String get scannerNetwork =>
      'The scanner downloads the first time you open it. Turn on the internet and try again';

  @override
  String get scannerFailed => 'Couldn\'t open the scanner. Please try again.';

  @override
  String get scannerWriteFailed =>
      'Couldn\'t save the pages. Check free space on your phone and try again.';

  @override
  String get scannerImportFailed => 'Couldn\'t open the photos';

  @override
  String scannerDropped(int max) {
    return 'A document can hold up to $max pages. The rest weren\'t added';
  }

  @override
  String get scannerReviewTitle => 'New scan';

  @override
  String scannerPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pages',
      one: '$count page',
    );
    return '$_temp0';
  }

  @override
  String get scannerNameLabel => 'Document name';

  @override
  String scannerDefaultName(String date) {
    return 'Scan $date';
  }

  @override
  String get scannerAddPage => 'Add page';

  @override
  String get scannerAddCamera => 'Scan with the camera';

  @override
  String get scannerAddCameraHint =>
      'Edges are found and straightened automatically';

  @override
  String get scannerAddGallery => 'From the gallery';

  @override
  String get scannerAddGalleryHint =>
      'The document in the photo is cropped automatically';

  @override
  String scannerLimit(int max) {
    return 'Up to $max pages per document';
  }

  @override
  String get scannerWriting => 'Preparing pages';

  @override
  String get scannerSavePdf => 'Save PDF';

  @override
  String get scannerShare => 'Share';

  @override
  String get scannerView => 'View';

  @override
  String get scannerSaved => 'Scan saved';

  @override
  String get scannerSavedAction => 'My scans';

  @override
  String get scannerSaveFailed =>
      'Couldn\'t save. Check free space on your phone and try again.';

  @override
  String get scannerBuildFailed =>
      'Couldn\'t prepare the PDF. Please try again.';

  @override
  String scannerPageTitle(int n) {
    return 'Page $n';
  }

  @override
  String scannerPageCounter(int page, int total) {
    return '$page / $total';
  }

  @override
  String get scannerPageRotate => 'Rotate';

  @override
  String get scannerPageDelete => 'Delete';

  @override
  String get scannerPageMoveEarlier => 'Move earlier';

  @override
  String get scannerPageMoveLater => 'Move later';

  @override
  String get scannerPageActions => 'Page actions';

  @override
  String scannerPageDeleted(int n) {
    return 'Page $n deleted';
  }

  @override
  String get scannerUndo => 'Undo';

  @override
  String get scannerDiscardTitle => 'Discard this scan?';

  @override
  String get scannerDiscardLead =>
      'The scanned pages will be deleted and can\'t be restored.';

  @override
  String get scannerDiscard => 'Leave without saving';

  @override
  String get scannerKeep => 'Keep editing';

  @override
  String get scannerEmptyReviewTitle => 'No pages left';

  @override
  String get scannerEmptyReviewText => 'Add a page or leave.';

  @override
  String get scannerListTitle => 'My scans';

  @override
  String get scannerMenu => 'My scans';

  @override
  String get scannerEmptyTitle => 'No scans yet';

  @override
  String get scannerEmptyText =>
      'Scan a document with the camera. The edges are straightened automatically and it becomes a PDF.';

  @override
  String get scannerEmptyNoScanner =>
      'This phone has no document scanner. Saved scans appear here.';

  @override
  String get scannerNew => 'Scan a document';

  @override
  String get scannerRename => 'Rename';

  @override
  String get scannerRenameTitle => 'Scan name';

  @override
  String get scannerRenameEmpty => 'Enter a name';

  @override
  String get scannerRenameFailed => 'Couldn\'t rename. Please try again.';

  @override
  String get scannerDeleteTitle => 'Delete scan';

  @override
  String get scannerDeleteLead =>
      'It will be removed completely and can\'t be restored.';

  @override
  String get scannerDeleted => 'Scan deleted';

  @override
  String get scannerDeleteFailed => 'Couldn\'t delete. Please try again.';

  @override
  String get scannerMissing => 'The scan file wasn\'t found';

  @override
  String get scannerOpenFailed => 'Couldn\'t open the scan';

  @override
  String get scannerPdfSubtitle => 'Scan';

  @override
  String scannerTotal(int count, String size) {
    return 'Total: $count · $size';
  }

  @override
  String get scannerToday => 'Today';

  @override
  String get scannerYesterday => 'Yesterday';

  @override
  String get scannerEditHint =>
      'Tap a page to edit it. Touch and hold to drag it into place.';

  @override
  String get scannerToolCrop => 'Crop';

  @override
  String get scannerToolFilter => 'Filter';

  @override
  String get scannerToolText => 'Text';

  @override
  String get scannerFilterOriginal => 'Original';

  @override
  String get scannerFilterLighten => 'Lighten';

  @override
  String get scannerFilterAuto => 'Enhance';

  @override
  String get scannerFilterBright => 'Magic color';

  @override
  String get scannerFilterEco => 'Eco';

  @override
  String get scannerFilterGray => 'Gray';

  @override
  String get scannerFilterBw => 'B&W';

  @override
  String get scannerFilterAll => 'Apply to all';

  @override
  String get scannerFilterAllDone => 'Filter applied to all pages';

  @override
  String get scannerCropTitle => 'Crop';

  @override
  String get scannerCropAuto => 'Auto';

  @override
  String get scannerCropFull => 'Full page';

  @override
  String get scannerCropApply => 'Apply';

  @override
  String get scannerCropHint => 'Drag the corners to the edges of the document';

  @override
  String get scannerCropInvalid =>
      'The corners are out of place. Put them on the document edges';

  @override
  String get scannerCropArea => 'Crop area';

  @override
  String get scannerTextTitle => 'Page text';

  @override
  String get scannerTextReading => 'Reading the text';

  @override
  String get scannerTextEmpty => 'No text found on this page';

  @override
  String get scannerTextEmptyHint =>
      'Make sure the page is sharp and the right way up.';

  @override
  String get scannerTextFailed => 'Couldn\'t read the text. Please try again.';

  @override
  String get scannerTextCopy => 'Copy';

  @override
  String get scannerTextCopied => 'Text copied';

  @override
  String get scannerTextNote => 'Check the text. Some letters may be misread.';

  @override
  String get scannerShareLead => 'How should we send the document?';

  @override
  String get scannerSharePdf => 'PDF file';

  @override
  String scannerSharePdfHint(String size) {
    return 'One file · $size';
  }

  @override
  String get scannerShareImages => 'Images (JPG)';

  @override
  String scannerShareImagesHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count images',
      one: '$count image',
    );
    return '$_temp0';
  }

  @override
  String get scannerRenderFailed =>
      'Couldn\'t process the page. It was kept as is.';

  @override
  String get scannerExportFailed =>
      'Couldn\'t prepare the images. Please try again.';

  @override
  String get scannerCameraModeIdCard => 'ID card';

  @override
  String get scannerCameraModeDocument => 'Document';

  @override
  String get scannerCameraModeBook => 'Book';

  @override
  String get scannerCameraModeText => 'Text';

  @override
  String get scannerCameraHintFind => 'Fit the document in the frame';

  @override
  String get scannerCameraHintHold => 'Hold still…';

  @override
  String get scannerCameraHintIdFront => 'Front of the ID card';

  @override
  String get scannerCameraHintIdBack => 'Now the back side';

  @override
  String get scannerCameraHintBook =>
      'Line up the middle of the book with the line';

  @override
  String get scannerCameraHintText => 'Fit the text in the frame';

  @override
  String get scannerCameraFlashOff => 'Flash off';

  @override
  String get scannerCameraFlashAuto => 'Flash auto';

  @override
  String get scannerCameraFlashOn => 'Flash on';

  @override
  String get scannerCameraHd => 'High quality';

  @override
  String get scannerCameraSettings => 'Camera settings';

  @override
  String get scannerCameraSettingsLead => 'Set up the camera your way.';

  @override
  String get scannerCameraAuto => 'Auto capture';

  @override
  String get scannerCameraAutoNote =>
      'Takes the photo once the document is still';

  @override
  String get scannerCameraGrid => 'Grid lines';

  @override
  String get scannerCameraGridNote => 'Helps you keep the shot straight';

  @override
  String get scannerCameraShoot => 'Take photo';

  @override
  String get scannerCameraGallery => 'Gallery';

  @override
  String get scannerCameraSingle => 'Single';

  @override
  String get scannerCameraBatch => 'Batch';

  @override
  String get scannerCameraDone => 'Done';

  @override
  String scannerCameraFinish(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pages captured',
      one: '$count page captured',
    );
    return '$_temp0. Finish';
  }

  @override
  String get scannerCameraProcessing => 'Preparing the document';

  @override
  String get scannerCameraDiscardTitle => 'Discard captured pages?';

  @override
  String get scannerCameraDiscardLead =>
      'If you close the camera, the captured pages won\'t be saved.';

  @override
  String get scannerCameraDiscardConfirm => 'Discard and close';

  @override
  String get scannerCameraDiscardCancel => 'Keep scanning';

  @override
  String get scannerCameraTipTitle => 'Try it with a sample';

  @override
  String get scannerCameraTipText => 'No document at hand? Scan a sample file';

  @override
  String get scannerCameraTipSkip => 'Skip';

  @override
  String get scannerCameraTipNext => 'Next step';

  @override
  String get scannerCameraTipImage => 'A sample document on a desk';

  @override
  String get scannerCaptureModesTitle => 'What are we scanning?';

  @override
  String get scannerCaptureModesLead => 'Choose a type. The app does the rest.';

  @override
  String get scannerCaptureModeDocument => 'Document';

  @override
  String get scannerCaptureModeDocumentHint => 'One or more pages';

  @override
  String get scannerCaptureModeIdCard => 'ID card';

  @override
  String get scannerCaptureModeIdCardHint => 'Both sides on one A4 page';

  @override
  String get scannerCaptureModeBook => 'Book';

  @override
  String get scannerCaptureModeBookHint => 'A spread becomes two pages';

  @override
  String get scannerCaptureModeText => 'Text';

  @override
  String get scannerCaptureModeTextHint =>
      'Turn the writing in a photo into text';

  @override
  String get scannerCaptureModeIdPhoto => 'ID photo';

  @override
  String get scannerCaptureModeIdPhotoHint =>
      '3×4 cm and other sizes, white background';

  @override
  String get scannerCaptureCamera => 'Camera';

  @override
  String get scannerCaptureGallery => 'Gallery';

  @override
  String get scannerCaptureRetake => 'Retake';

  @override
  String get scannerCaptureAgain => 'Scan again';

  @override
  String get scannerCaptureEmptyTitle => 'No pages came through';

  @override
  String get scannerCaptureEmptyText => 'Please try scanning again.';

  @override
  String get scannerCaptureComposeFailed =>
      'Couldn\'t prepare the page. Please try again.';

  @override
  String get scannerCaptureIdHeadline => 'Capture both sides';

  @override
  String get scannerCaptureIdLead =>
      'Both sides go on one A4 page at their real size.';

  @override
  String get scannerCaptureIdFront => 'Front';

  @override
  String get scannerCaptureIdBack => 'Back';

  @override
  String get scannerCaptureIdFrontPrompt => 'Place the card front side up';

  @override
  String get scannerCaptureIdBackPrompt => 'Now turn the card over';

  @override
  String get scannerCaptureIdBackWait => 'Capture the front first';

  @override
  String get scannerCaptureIdFrontOnly =>
      'Without the back, only the front goes on the page.';

  @override
  String get scannerCaptureBookLead =>
      'Move the line to the fold between the pages.';

  @override
  String scannerCaptureBookCounter(int index, int count) {
    return '$index / $count';
  }

  @override
  String scannerCaptureBookSpread(int n) {
    return 'Spread $n';
  }

  @override
  String get scannerCaptureBookLeft => 'Left page';

  @override
  String get scannerCaptureBookRight => 'Right page';

  @override
  String get scannerCaptureBookCenter => 'Centre';

  @override
  String get scannerCaptureBookSplit => 'Split into pages';

  @override
  String scannerCaptureBookResult(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'You\'ll get $count pages',
      one: 'You\'ll get $count page',
    );
    return '$_temp0';
  }

  @override
  String get scannerCaptureBookLine => 'Split line';

  @override
  String get scannerCaptureBookLoading => 'Preparing the spreads';

  @override
  String scannerCaptureTextProgress(int done, int total) {
    return '$done of $total pages read';
  }

  @override
  String scannerCaptureTextWords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count words',
      one: '$count word',
    );
    return '$_temp0';
  }

  @override
  String get scannerCaptureTextSaveAll => 'Save all';

  @override
  String get scannerCaptureTextSaveHint => 'The pages go to My scans as a PDF.';

  @override
  String get scannerCaptureTextSaved => 'Saved';

  @override
  String get scannerCaptureTextFile => 'Send as a file';

  @override
  String get scannerCaptureTextFileLead =>
      'Which format should the text be in?';

  @override
  String get scannerCaptureTextWord => 'Word document';

  @override
  String get scannerCaptureTextWordHint => 'DOCX · editable';

  @override
  String get scannerCaptureTextTxt => 'Text file';

  @override
  String get scannerCaptureTextTxtHint => 'TXT · opens in any app';

  @override
  String get scannerCaptureTextFileFailed =>
      'Couldn\'t prepare the file. Please try again.';

  @override
  String get scannerCaptureTextPageFailed => 'This page couldn\'t be read';

  @override
  String get scannerCaptureTextPageEmpty => 'No text on this page';

  @override
  String get scannerCaptureTextCopyPage => 'Copy the page text';

  @override
  String get scannerCaptureTextUnavailable => 'This phone can\'t read text';

  @override
  String get scannerCaptureTextModel =>
      'A text model needs to download first. Turn on the internet and try again.';

  @override
  String get scannerCapturePhotoHeadline => 'Take or choose a photo';

  @override
  String get scannerCapturePhotoLead =>
      'Look straight at the camera. Keep the light even on your face.';

  @override
  String get scannerCapturePhotoTake => 'Take a photo';

  @override
  String get scannerCapturePhotoTakeHint => 'Opens the camera';

  @override
  String get scannerCapturePhotoPick => 'Choose from the gallery';

  @override
  String get scannerCapturePhotoPickHint => 'From a photo you have';

  @override
  String get scannerCapturePhotoPreparing => 'Preparing the photo';

  @override
  String get scannerCapturePhotoNoPerson =>
      'No person found in the photo. Choose another one.';

  @override
  String get scannerCapturePhotoSize => 'Size';

  @override
  String get scannerCapturePhotoBackground => 'Background';

  @override
  String get scannerCapturePhotoBgWhite => 'White';

  @override
  String get scannerCapturePhotoBgBlue => 'Light blue';

  @override
  String get scannerCapturePhotoBgGrey => 'Grey';

  @override
  String get scannerCapturePhotoSize3x4 => '3×4 cm';

  @override
  String get scannerCapturePhotoSize35x45 => '3.5×4.5 cm';

  @override
  String get scannerCapturePhotoSize5x5 => '5×5 cm';

  @override
  String get scannerCapturePhotoSize4x6 => '4×6 cm';

  @override
  String get scannerCapturePhotoSize3x4Hint => 'For most documents';

  @override
  String get scannerCapturePhotoSize35x45Hint => 'Passport and visa';

  @override
  String get scannerCapturePhotoSize5x5Hint => 'US visa, 2×2 in';

  @override
  String get scannerCapturePhotoSize4x6Hint =>
      'Certificates and personal files';

  @override
  String get scannerCapturePhotoGuide =>
      'Fit the head inside the oval. Drag the photo or pinch to zoom.';

  @override
  String get scannerCapturePhotoFit => 'Auto';

  @override
  String get scannerCapturePhotoChange => 'Another photo';

  @override
  String get scannerCapturePhotoResultTitle => 'Your photo is ready';

  @override
  String get scannerCapturePhotoResultLead =>
      'Choose a single photo or a print sheet.';

  @override
  String get scannerCapturePhotoSingle => 'Single photo';

  @override
  String scannerCapturePhotoSingleHint(String size) {
    return 'JPG · $size';
  }

  @override
  String get scannerCapturePhotoSheetA4 => 'A4 sheet';

  @override
  String get scannerCapturePhotoSheet10x15 => '10×15 cm photo paper';

  @override
  String scannerCapturePhotoCopies(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count photos',
      one: '$count photo',
    );
    return '$_temp0';
  }

  @override
  String get scannerCapturePhotoSaveScans => 'Save to My scans';

  @override
  String get scannerCapturePhotoFailed =>
      'Couldn\'t prepare the photo. Please try again.';

  @override
  String get scannerCapturePhotoFrame => 'Photo frame';

  @override
  String get scannerDocRetake => 'Retake';

  @override
  String get scannerDocRotateLeft => 'Left';

  @override
  String get scannerDocAnnotate => 'Annotate';

  @override
  String get scannerDocDone => 'Done';

  @override
  String get scannerDocCompare => 'Compare';

  @override
  String get scannerDocCompareOriginal => 'Original';

  @override
  String get scannerDocCompareResult => 'Result';

  @override
  String get scannerDocPrev => 'Previous page';

  @override
  String get scannerDocNext => 'Next page';

  @override
  String get scannerDocDeletePage => 'Delete page';

  @override
  String get scannerDocRetakeHint => 'A new photo will replace this page';

  @override
  String get scannerDocAdd => 'Add';

  @override
  String get scannerDocEdit => 'Edit';

  @override
  String get scannerDocWord => 'To Word';

  @override
  String get scannerDocSignAction => 'Sign';

  @override
  String get scannerDocContinue => 'Continue adding pages';

  @override
  String get scannerDocGrid => 'Grid view';

  @override
  String get scannerDocList => 'List view';

  @override
  String get scannerDocSelect => 'Select';

  @override
  String get scannerDocSelectAll => 'Select all';

  @override
  String get scannerDocSelectNone => 'Deselect all';

  @override
  String get scannerDocSelectHint => 'Select pages';

  @override
  String get scannerDocMore => 'More';

  @override
  String get scannerDocSendElsewhere => 'Send to files or chat';

  @override
  String get scannerDocViewPdf => 'View PDF';

  @override
  String get scannerDocShareImages => 'Share as images';

  @override
  String get scannerDocSaved => 'Saved to My scans';

  @override
  String get scannerDocWordWorking => 'Reading text…';

  @override
  String get scannerDocWordFailed => 'Couldn\'t prepare the Word document';

  @override
  String get scannerDocWordEmpty => 'No text found on the pages';

  @override
  String get scannerDocOpenFailed => 'Couldn\'t open the scan';

  @override
  String get scannerDocLeaveTitle => 'Save changes?';

  @override
  String get scannerDocLeaveLead =>
      'Changes to the document aren\'t saved yet.';

  @override
  String get scannerDocLeaveSave => 'Save';

  @override
  String get scannerDocLeaveDiscard => 'Leave without saving';

  @override
  String scannerDocSelected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count selected',
      one: '$count selected',
    );
    return '$_temp0';
  }

  @override
  String scannerDocPagesDeleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pages deleted',
      one: '$count page deleted',
    );
    return '$_temp0';
  }

  @override
  String scannerDocPageBadge(int page, int total) {
    return '$page/$total';
  }

  @override
  String scannerDocPageLabel(int page, int total) {
    return 'Page $page of $total';
  }

  @override
  String get scannerEditorTitle => 'Edit';

  @override
  String get scannerEditorTool => 'Edit';

  @override
  String get scannerEditorUndo => 'Undo';

  @override
  String get scannerEditorRedo => 'Redo';

  @override
  String get scannerEditorApply => 'Apply';

  @override
  String get scannerEditorDiscardTitle => 'Discard edits?';

  @override
  String get scannerEditorDiscardLead =>
      'Changes that were not applied will be lost.';

  @override
  String get scannerEditorSelect => 'Select';

  @override
  String get scannerEditorPen => 'Pen';

  @override
  String get scannerEditorMarker => 'Marker';

  @override
  String get scannerEditorErase => 'Eraser';

  @override
  String get scannerEditorRect => 'Box';

  @override
  String get scannerEditorArrow => 'Arrow';

  @override
  String get scannerEditorText => 'Text';

  @override
  String get scannerEditorSign => 'Signature';

  @override
  String get scannerEditorWatermark => 'Watermark';

  @override
  String get scannerEditorAdjust => 'Adjust';

  @override
  String get scannerEditorBrightness => 'Brightness';

  @override
  String get scannerEditorContrast => 'Contrast';

  @override
  String get scannerEditorSelectHint =>
      'Tap a mark to move, resize or delete it.';

  @override
  String get scannerEditorSelectedHint =>
      'Drag with a finger. Use two fingers to resize or rotate.';

  @override
  String get scannerEditorTextTitle => 'Add text';

  @override
  String get scannerEditorTextHint => 'Type the text';

  @override
  String get scannerEditorAdd => 'Add';

  @override
  String get scannerEditorSignTitle => 'Add signature';

  @override
  String get scannerEditorSignLead => 'Draw your signature with a finger.';

  @override
  String get scannerEditorSignHere => 'Sign here';

  @override
  String get scannerEditorClear => 'Clear';

  @override
  String get scannerEditorPlace => 'Place';

  @override
  String get scannerEditorWatermarkHint => 'For example: COPY';

  @override
  String get scannerEditorWatermarkTiled => 'Across the page';

  @override
  String get scannerEditorOpacity => 'Opacity';

  @override
  String get scannerEditorRemove => 'Remove';

  @override
  String get scannerEditorStudioPages => 'All pages';

  @override
  String get scannerEditorStudioOcr => 'Extract text';

  @override
  String get scannerEditorStudioPreparing => 'Preparing the photo';

  @override
  String get scannerEditorCameraHint => 'Fit the document in the frame';

  @override
  String get scannerEditorCameraCropping => 'Cropping the document';

  @override
  String get scannerEditorCameraFlash => 'Flash';

  @override
  String get scannerEditorCameraShoot => 'Take photo';

  @override
  String get scannerEditorMarkDelete => 'Delete item';

  @override
  String get scannerEditorMarkResize => 'Resize and rotate';

  @override
  String get scannerEditorMarkRotate => 'Rotate';

  @override
  String get scannerEditorPageMenu => 'Page actions';

  @override
  String get scannerEditorClearMarks => 'Clear marks';

  @override
  String get scannerEditorPageOnly => 'Applies to this page only';

  @override
  String get scannerEditorSharpness => 'Sharpness';

  @override
  String get scannerEditorEnhancing => 'Enhancing';

  @override
  String get scannerHubDocument => 'Document';

  @override
  String get scannerHubDocumentLead =>
      'Edges are found and straightened for you';

  @override
  String get scannerHubIdCard => 'ID card';

  @override
  String get scannerHubIdCardLead => 'Front and back on one page at real size';

  @override
  String get scannerHubBook => 'Book';

  @override
  String get scannerHubBookLead => 'A spread is split into two pages';

  @override
  String get scannerHubText => 'Text';

  @override
  String get scannerHubTextLead => 'Writing on the page becomes text';

  @override
  String get scannerHubModesTitle => 'What are we scanning?';

  @override
  String get scannerHubModesHint => 'Press and hold to choose the scan type';

  @override
  String get scannerHubSearch => 'Search by name';

  @override
  String get scannerHubRecent => 'Recent';

  @override
  String get scannerHubNoResults => 'No document with this name';

  @override
  String get scannerHubTips =>
      'Place the document on a flat surface in good light. The camera finds the edges. After saving you can share the PDF.';

  @override
  String get screenPrivacyCapturedTitle => 'Screen recording is on';

  @override
  String get screenPrivacyCapturedText =>
      'The document sample is hidden while your screen is being recorded or mirrored. Stop it and the text will come back.';

  @override
  String get screenPrivacyScreenshot =>
      'The document sample is protected and won\'t appear in screenshots.';

  @override
  String get screenPrivacyFailedTitle =>
      'Protected view couldn\'t be turned on';

  @override
  String get screenPrivacyFailedText =>
      'The document sample is shown only in protected mode. Please try again.';

  @override
  String get securityTitle => 'Security';

  @override
  String get securityStatusBoth => '2FA and app lock are on';

  @override
  String get securityStatusTfa => '2FA is on';

  @override
  String get securityStatusLock => 'App lock is on';

  @override
  String get securityStatusOff => 'Protection is off';

  @override
  String get securityLockGroup => 'App lock';

  @override
  String get securityLockLead =>
      'Even if someone else gets hold of your phone, your data in the app stays private.';

  @override
  String get securityPinSwitch => 'Lock with a PIN code';

  @override
  String get securityPinSwitchHint =>
      'A 4-digit PIN code is asked when you open the app';

  @override
  String get securityBioRowFace => 'Unlock with Face ID';

  @override
  String get securityBioRowTouch => 'Unlock with Touch ID';

  @override
  String get securityBioNameFace => 'Face ID';

  @override
  String get securityBioNameTouch => 'Touch ID';

  @override
  String get securityBioNameFinger => 'Fingerprint unlock';

  @override
  String get securityBioNameFaceUnlock => 'Face unlock';

  @override
  String get securityBioNameBoth => 'Fingerprint or face unlock';

  @override
  String get securityBioNameOther => 'Biometric unlock';

  @override
  String get securityBioHint => 'Instantly, no PIN needed';

  @override
  String get securityBioUnavailable =>
      'Not set up on this phone or not allowed';

  @override
  String get securityBioWeak =>
      'This phone\'s biometrics aren\'t secure enough';

  @override
  String get securityBioOpenSettings => 'Open settings';

  @override
  String get securityAutoLock => 'Auto-lock';

  @override
  String get securityAutoLockSheet =>
      'When should it lock after you leave the app?';

  @override
  String get securityAutoLockNow => 'Immediately';

  @override
  String get securityAutoLockNowHint => 'As soon as you leave the app';

  @override
  String securityAutoLockMinutes(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'After $n minutes',
      one: 'After 1 minute',
    );
    return '$_temp0';
  }

  @override
  String get securityChangePin => 'Change PIN code';

  @override
  String get securityLockOffDone => 'App lock is off';

  @override
  String get securityBioEnableFailed => 'Couldn\'t verify. Please try again';

  @override
  String get securitySaveFailed =>
      'Couldn\'t save the setting. Please try again';

  @override
  String get securityLoadFailed => 'Couldn\'t load the lock settings';

  @override
  String get securityPinCreateTitle => 'Create a PIN code';

  @override
  String get securityPinCreateText => '4 digits only you know';

  @override
  String get securityPinRepeatTitle => 'Repeat your PIN code';

  @override
  String get securityPinRepeatText => 'Enter it once more to be sure';

  @override
  String get securityPinMismatch =>
      'The PIN codes didn\'t match. Create it again';

  @override
  String get securityPinWeak =>
      'This PIN code is easy to guess. Choose another one';

  @override
  String get securityPinCurrentTitle => 'Enter your current PIN code';

  @override
  String get securityPinNewTitle => 'Create a new PIN code';

  @override
  String get securityPinOffTitle => 'Enter your PIN code to turn off the lock';

  @override
  String get securityPinVerifyTitle => 'Enter your PIN code to continue';

  @override
  String get securityPinDoneTitle => 'App lock is on';

  @override
  String get securityPinDoneText =>
      'From now on, the app asks for your PIN code when you open it.';

  @override
  String get securityBioOfferText =>
      'Next time you can get in instantly, without the code.';

  @override
  String get securityBioEnableFace => 'Turn on Face ID';

  @override
  String get securityBioEnableTouch => 'Turn on Touch ID';

  @override
  String get securityBioEnableOther => 'Turn on biometric unlock';

  @override
  String get securityLater => 'Later';

  @override
  String get securityPinChangedTitle => 'PIN code changed';

  @override
  String get securityPinChangedText => 'Use the new PIN code next time.';

  @override
  String get securityLockTitle => 'Enter your PIN code';

  @override
  String get securityLockA11y => 'App is locked';

  @override
  String securityLockDigitsA11y(int count, int total) {
    return 'PIN code: $count of $total';
  }

  @override
  String get securityLockVerifying => 'Checking';

  @override
  String get securityLockWrong => 'Wrong PIN code';

  @override
  String securityLockWarnSignOut(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n more wrong tries will log you out',
      one: 'Last try: a wrong PIN will log you out',
    );
    return '$_temp0';
  }

  @override
  String get securityLockCooldown => 'Too many attempts. Please wait';

  @override
  String securityLockCooldownA11y(String time) {
    return 'Try again in $time';
  }

  @override
  String get securityVerifyFailed => 'Couldn\'t check. Please enter it again';

  @override
  String get securityLockForgot => 'Forgot your PIN code?';

  @override
  String get securityForgotTitle => 'Reset PIN code';

  @override
  String get securityForgotText =>
      'You\'ll log out and sign in again with your phone number and password. The app lock turns off. You can turn it back on in Security.';

  @override
  String get securityForgotConfirm => 'Log out and sign in again';

  @override
  String get securitySignedOutTitle => 'You\'ve been logged out';

  @override
  String securitySignedOutText(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'The PIN code was entered wrong $n times',
    );
    return '$_temp0. To protect your data, you\'ve been logged out. Sign in again with your phone number and password.';
  }

  @override
  String get securityGotIt => 'Got it';

  @override
  String get securityReadErrorTitle => 'Couldn\'t check the lock';

  @override
  String get securityReadErrorText =>
      'For your safety, log out and sign in again.';

  @override
  String get securityBioFailed => 'Couldn\'t verify. Enter your PIN code';

  @override
  String securityBioLocked(String method) {
    return '$method is temporarily locked. Enter your PIN code';
  }

  @override
  String securityBioGone(String method) {
    return '$method isn\'t available. Enter your PIN code';
  }

  @override
  String securityBioChanged(String method) {
    return 'The biometric data on this phone has changed. For your safety, $method was turned off. Enter your PIN code.';
  }

  @override
  String get securityBioReasonUnlock => 'Confirm to open the app';

  @override
  String get securityBioReasonEnable => 'Confirm to turn on biometric unlock';

  @override
  String get securityBioUsePin => 'Enter PIN code';

  @override
  String get securityLockIncomingCall => 'Incoming call. Unlock to answer';

  @override
  String get securityStepUpTitle => 'Confirm the action';

  @override
  String get securityStepUpLead =>
      'This is an important action. Enter a confirmation code to continue.';

  @override
  String securityStepUpSent(String method) {
    return 'We sent a code via $method. Enter it to continue.';
  }

  @override
  String get securityStepUpSentPlain => 'We sent a code. Enter it to continue.';

  @override
  String get sellerCabinetRoleAdvocate => 'Advocate';

  @override
  String get sellerCabinetRoleLawyer => 'Lawyer';

  @override
  String get sellerCabinetPendingTitle => 'Account awaiting admin approval';

  @override
  String sellerCabinetLimitedReason(String reason) {
    return 'Reason: $reason';
  }

  @override
  String get sellerCabinetStatusTitle => 'Account status';

  @override
  String get sellerCabinetStatusApproved => 'Verified';

  @override
  String get sellerCabinetStatusUnknown => 'Unknown status';

  @override
  String get sellerCabinetRegion => 'Region';

  @override
  String get sellerCabinetOnboardingDoneLead =>
      'All steps are complete. Your profile is under review.';

  @override
  String get sellerCabinetOnboardingEmpty =>
      'There are no steps to complete yet.';

  @override
  String get sellerCabinetStepProfile => 'Profile';

  @override
  String get sellerCabinetStepDocuments => 'Documents';

  @override
  String get sellerCabinetStepServices => 'Services';

  @override
  String sellerCabinetStepN(int n) {
    return 'Step $n';
  }

  @override
  String get sellerCabinetStepDone => 'Done';

  @override
  String get sellerCabinetStepRequired => 'Required';

  @override
  String get sellerCabinetStepOptional => 'Optional';

  @override
  String get sellerCabinetStepFill => 'Fill in';

  @override
  String get sellerCabinetDocUpload => 'Upload document';

  @override
  String get sellerCabinetDocUploading => 'Uploading…';

  @override
  String get sellerCabinetDocUploaded => 'Document uploaded.';

  @override
  String get sellerCabinetDocTooBig => 'The file is larger than 15 MB.';

  @override
  String get sellerCabinetDocType => 'PDF, JPG or PNG only, up to 15 MB.';

  @override
  String get sellerCabinetSubmit => 'Submit for review';

  @override
  String get sellerCabinetSubmitted =>
      'Sent to a moderator. Review within 24 hours.';

  @override
  String get sellerCabinetSubmitProcess =>
      'Sending your application to a moderator.';

  @override
  String get sellerCabinetSubmitDoneTitle => 'Application sent';

  @override
  String get sellerCabinetSubmitDoneText =>
      'It will be reviewed within 24 hours. Orders open once you\'re verified.';

  @override
  String get sellerCabinetReviewDoneText =>
      'An operator will check it. You\'ll see the result on this page.';

  @override
  String get sellerCabinetLicDoneTitle => 'Certificate sent';

  @override
  String get sellerCabinetAchDoneTitle => 'Achievement sent';

  @override
  String get sellerCabinetSubmitIncomplete =>
      'Complete all required steps first.';

  @override
  String get sellerCabinetIdentityWebOnly =>
      'Verify your identity with OneID or MyID on the website.';

  @override
  String get sellerCabinetToday => 'Today';

  @override
  String get sellerCabinetFinance => 'Finances';

  @override
  String get sellerCabinetMetricsTitle => 'My metrics';

  @override
  String sellerCabinetMinutes(int n) {
    return '$n min';
  }

  @override
  String get sellerCabinetNewOrders => 'New orders';

  @override
  String get sellerCabinetNewOrdersEmpty =>
      'No orders are waiting for your answer';

  @override
  String get sellerCabinetNewOrdersEmptyText =>
      'A new order will show up here. The time to answer is shown on its card.';

  @override
  String get sellerCabinetProfessionalTitle => 'Professional details';

  @override
  String get sellerCabinetPlans => 'Plans';

  @override
  String get sellerCabinetVerifyTitle => 'Verification';

  @override
  String get sellerCabinetVerifyLead =>
      'Request a verified badge for your profile.';

  @override
  String get sellerCabinetVerifyCta => 'Request verification';

  @override
  String get sellerCabinetVerifyRequested =>
      'Verification requested. We\'ll review your profile.';

  @override
  String get sellerCabinetLanguages => 'Languages';

  @override
  String get sellerCabinetLawyerYears => 'Experience as a lawyer (years)';

  @override
  String get sellerCabinetStatsError =>
      'Total cases can\'t be fewer than the sum of full and partial wins.';

  @override
  String get sellerCabinetAreasTitle => 'Practice areas';

  @override
  String get sellerCabinetRegionHint => 'Select region';

  @override
  String get sellerCabinetDistrict => 'District / city';

  @override
  String get sellerCabinetDistrictHint => 'e.g. Yunusabad';

  @override
  String get sellerCabinetStructure => 'Advocate structure';

  @override
  String get sellerCabinetStructureHint => 'Select a structure';

  @override
  String get sellerCabinetStructureByuro => 'Advocate bureau';

  @override
  String get sellerCabinetStructureFirma => 'Advocate firm';

  @override
  String get sellerCabinetStructureHayat => 'Bar collegium';

  @override
  String get sellerCabinetOrgName => 'Structure name';

  @override
  String get sellerCabinetOrgNameHint => 'Bureau / firm name or address';

  @override
  String get sellerCabinetPreAdvocateYears =>
      'Experience before advocacy (years)';

  @override
  String get sellerCabinetPracticeStartedAt => 'Advocate status date';

  @override
  String get sellerCabinetEducationHint => 'University, degree';

  @override
  String get sellerCabinetBioHint =>
      'For example: member of the Tashkent City Bar, 9 years of practice. I specialise in civil and family disputes, inheritance and property, and have represented clients in court in more than 200 cases.';

  @override
  String get sellerCabinetFixErrors => 'Fix the highlighted fields.';

  @override
  String get sellerCabinetSaved => 'Profile saved.';

  @override
  String get sellerCabinetRegionTashkent => 'Tashkent city';

  @override
  String get sellerCabinetRegionSamarkand => 'Samarkand';

  @override
  String get sellerCabinetRegionFergana => 'Fergana';

  @override
  String get sellerCabinetRegionBukhara => 'Bukhara';

  @override
  String get sellerCabinetRegionNamangan => 'Namangan';

  @override
  String get sellerCabinetRegionAndijan => 'Andijan';

  @override
  String get sellerCabinetRegionKashkadarya => 'Kashkadarya';

  @override
  String get sellerCabinetRegionKhorezm => 'Khorezm';

  @override
  String get sellerCabinetRegionJizzakh => 'Jizzakh';

  @override
  String get sellerCabinetRegionNavoi => 'Navoi';

  @override
  String get sellerCabinetRegionKarakalpakstan => 'Republic of Karakalpakstan';

  @override
  String get sellerCabinetRegionSyrdarya => 'Syrdarya';

  @override
  String get sellerCabinetRegionSurkhandarya => 'Surkhandarya';

  @override
  String get sellerCabinetRegionTashkentRegion => 'Tashkent region';

  @override
  String get sellerCabinetLangUz => 'Uzbek';

  @override
  String get sellerCabinetLangRu => 'Russian';

  @override
  String get sellerCabinetLangEn => 'English';

  @override
  String get sellerCabinetLangKaa => 'Karakalpak';

  @override
  String get sellerCabinetLangTr => 'Turkish';

  @override
  String get sellerCabinetLangAr => 'Arabic';

  @override
  String get sellerCabinetAreasSearch => 'Search practice areas';

  @override
  String sellerCabinetAreasSelected(int n) {
    return '$n selected';
  }

  @override
  String get sellerCabinetAreasAdvocateOnly => 'Advocates only';

  @override
  String get sellerCabinetServicesAdd => 'Add service';

  @override
  String get sellerCabinetServiceActive => 'Active';

  @override
  String get sellerCabinetServicePaused => 'Paused';

  @override
  String get sellerCabinetServiceInactive => 'Inactive';

  @override
  String get sellerCabinetServiceStatusLabel => 'Service status';

  @override
  String get sellerCabinetStatusSavedActive => 'Service activated';

  @override
  String get sellerCabinetStatusSavedPaused => 'Service paused';

  @override
  String get sellerCabinetStatusSavedInactive => 'Service deactivated';

  @override
  String get sellerCabinetServiceAdded => 'Service added';

  @override
  String get sellerCabinetServiceSaved => 'Changes saved';

  @override
  String get sellerCabinetServiceRemoved => 'Service removed';

  @override
  String get sellerCabinetRemoveTitle => 'Remove service';

  @override
  String sellerCabinetRemoveText(String title) {
    return '“$title” will be removed from your list. The catalogue service stays, and you can add it back any time.';
  }

  @override
  String sellerCabinetCappedHint(String price) {
    return 'Price capped: the client pays $price.';
  }

  @override
  String get sellerCabinetServiceAddTitle => 'Add service';

  @override
  String get sellerCabinetServiceEditTitle => 'Edit service';

  @override
  String get sellerCabinetServicePrice => 'Price';

  @override
  String sellerCabinetBand(String max, String min) {
    return 'Allowed range: $min – $max';
  }

  @override
  String sellerCabinetUseRecommended(String price) {
    return 'Recommended: $price';
  }

  @override
  String get sellerCabinetNoCatalogPrice =>
      'This service has no catalog price, so you can\'t set one. You can add it without a price, but clients won\'t see it until a price is set.';

  @override
  String get sellerCabinetServiceNote => 'Experience note';

  @override
  String get sellerCabinetServiceNoteHelp =>
      'Clients see this on the service card.';

  @override
  String get sellerCabinetServicePolicy =>
      'I agree to the pricing policy: I set the price myself, it does not exceed the maximum, and a change applies only to new orders.';

  @override
  String get sellerCabinetPolicyRequired =>
      'Accept the pricing policy to save.';

  @override
  String get sellerCabinetPriceRequired => 'Enter a price. It can\'t be 0.';

  @override
  String get sellerCabinetErrAboveMax =>
      'The price is above the maximum for this service. Lower it and save again.';

  @override
  String sellerCabinetErrAboveMaxValue(String max) {
    return 'The price must not exceed the maximum ($max).';
  }

  @override
  String get sellerCabinetErrBelowMin =>
      'The price is below the lowest allowed price. Raise the price and save again.';

  @override
  String sellerCabinetErrBelowMinValue(String min) {
    return 'The price must be at least $min.';
  }

  @override
  String get sellerCabinetErrNoPrice =>
      'This service has no catalog price, so a price can\'t be set. Leave the price empty.';

  @override
  String sellerCabinetErrRange(String max, String min) {
    return 'The price must be between $min and $max.';
  }

  @override
  String get sellerCabinetErrAdvocateOnly =>
      'Only advocates can add this service.';

  @override
  String get sellerCabinetErrPendingAccount =>
      'Service management opens once an admin verifies your profile.';

  @override
  String get sellerCabinetErrNotFound =>
      'Service or specialist not found. The list was refreshed.';

  @override
  String get sellerCabinetCatalogCategory => 'Category';

  @override
  String get sellerCabinetCatalogAll => 'All categories';

  @override
  String get sellerCabinetCatalogEmpty =>
      'There are no services in this section yet.';

  @override
  String get sellerCabinetCatalogLocked =>
      'This service can\'t be chosen right now.';

  @override
  String get sellerCabinetCatalogAdded => 'Added';

  @override
  String get sellerCabinetCatalogAdvocateOnly => 'Advocates only';

  @override
  String sellerCabinetFromPrice(String price) {
    return 'from $price';
  }

  @override
  String get sellerCabinetServicesPendingTitle =>
      'Your profile is awaiting verification';

  @override
  String get sellerCabinetServicesPendingAction => 'Get verified';

  @override
  String get sellerCabinetLegacyNote =>
      'For now, pick the services you provide. After verification you\'ll manage them fully on this page.';

  @override
  String get sellerCabinetLegacyLead =>
      'Pick the legal services you offer. Tezkor Himoya will send you matching client requests.';

  @override
  String get sellerCabinetLegacyAdvocateOnlyHidden =>
      'Advocate-only services are not listed.';

  @override
  String get sellerCabinetLegacyPrices => 'Prices';

  @override
  String get sellerCabinetLegacyPricesBand =>
      'Keep the price within 70–100 % of the recommended one.';

  @override
  String get sellerCabinetLegacyNoRecommended =>
      'No base price in the catalogue. The price is saved unchecked';

  @override
  String get sellerCabinetLegacyPolicyAgree =>
      'I accept the terms and the pricing policy';

  @override
  String get sellerCabinetLegacyPolicyHint =>
      'A price change affects new orders only; the commission is inside the price.';

  @override
  String get sellerCabinetLegacyPolicyRequired =>
      'Accept the terms and pricing policy to save.';

  @override
  String sellerCabinetLegacyPriceOut(String max, String min) {
    return 'The price must be within the allowed range: $min – $max.';
  }

  @override
  String get sellerCabinetLegacySaved => 'Services saved';

  @override
  String get sellerCabinetWorkDays => 'Working days and hours';

  @override
  String get sellerCabinetDayMon => 'Monday';

  @override
  String get sellerCabinetDayTue => 'Tuesday';

  @override
  String get sellerCabinetDayWed => 'Wednesday';

  @override
  String get sellerCabinetDayThu => 'Thursday';

  @override
  String get sellerCabinetDayFri => 'Friday';

  @override
  String get sellerCabinetDaySat => 'Saturday';

  @override
  String get sellerCabinetDaySun => 'Sunday';

  @override
  String get sellerCabinetDayOff => 'Day off';

  @override
  String get sellerCabinetDeadlinesTitle => 'Response deadlines';

  @override
  String get sellerCabinetDeadlineRange => 'Enter 1 to 1440 minutes.';

  @override
  String get sellerCabinetAvailabilitySaved => 'Working hours saved.';

  @override
  String get sellerCabinetPracticeLead =>
      'Your advocate tenure counts from the status date on your certificate, minus suspension periods. Only the Tezkor Himoya system keeps the count.';

  @override
  String get sellerCabinetPracticeNotSubmitted => 'Certificate not submitted';

  @override
  String get sellerCabinetPracticePending => 'In Tezkor Himoya review';

  @override
  String get sellerCabinetPracticeApproved => 'Verified';

  @override
  String get sellerCabinetPracticeRejected => 'Rejected';

  @override
  String get sellerCabinetPracticeChanges => 'Needs rework';

  @override
  String get sellerCabinetVerifiedAt => 'Verified on';

  @override
  String get sellerCabinetLicCertificateNumber => 'Certificate number';

  @override
  String get sellerCabinetLicIssuingAuthority => 'Issuing authority';

  @override
  String get sellerCabinetLicHolderName => 'Holder\'s full name';

  @override
  String get sellerCabinetLicLicenseNumber => 'Licence number';

  @override
  String get sellerCabinetPracticeReupload => 'Send a new certificate';

  @override
  String get sellerCabinetPracticeUpload => 'Upload certificate';

  @override
  String get sellerCabinetPracticeResubmit => 'Submit again';

  @override
  String get sellerCabinetPracticeOnlyBackend =>
      'Experience and dates can\'t be changed in profile settings. They change only through a verified certificate.';

  @override
  String get sellerCabinetSuspensions => 'Suspension periods';

  @override
  String get sellerCabinetSuspOpen => 'ongoing';

  @override
  String sellerCabinetDaysN(int n) {
    return '$n days';
  }

  @override
  String get sellerCabinetLegalBasis => 'Legal basis';

  @override
  String get sellerCabinetSuspExcluded =>
      'Suspension periods don\'t count toward tenure.';

  @override
  String get sellerCabinetAdvocateOnly =>
      'This section is for advocate accounts only.';

  @override
  String get sellerCabinetLicFlowTitle => 'Advocate certificate';

  @override
  String get sellerCabinetLicFlowNote =>
      'The software reads the document and suggests the values. Check them and fix them if needed.';

  @override
  String get sellerCabinetLicSecFile => 'Certificate file';

  @override
  String get sellerCabinetLicSecFileHint =>
      'A clear scan or photo of the certificate.';

  @override
  String get sellerCabinetLicSecData => 'Certificate details';

  @override
  String get sellerCabinetLicSecDataWait =>
      'Wait for the software to finish reading…';

  @override
  String get sellerCabinetLicSecDataHint => 'Enter them as on the certificate.';

  @override
  String get sellerCabinetPickFile => 'Choose a file';

  @override
  String get sellerCabinetReplaceFile => 'Choose another file';

  @override
  String sellerCabinetUploadingPct(int n) {
    return 'Uploading… $n%';
  }

  @override
  String get sellerCabinetEvProcessing => 'Software is reading…';

  @override
  String get sellerCabinetEvAnalyzed => 'Read. Check the values';

  @override
  String get sellerCabinetEvManual =>
      'The software couldn\'t read it. Enter the values yourself';

  @override
  String get sellerCabinetEvUploaded => 'Uploaded';

  @override
  String get sellerCabinetAiSuggestion => 'AI suggestion, please check';

  @override
  String get sellerCabinetOptional => 'optional';

  @override
  String get sellerCabinetLicIssueEvidence =>
      'Upload the certificate file first.';

  @override
  String get sellerCabinetLicIssueProcessing =>
      'Wait for the software to read the certificate.';

  @override
  String get sellerCabinetLicIssueHolder => 'Enter the holder\'s full name.';

  @override
  String get sellerCabinetLicIssueCertificate =>
      'Enter the certificate number.';

  @override
  String get sellerCabinetLicIssueAuthority => 'Enter the issuing authority.';

  @override
  String get sellerCabinetLicIssueDate =>
      'Pick the status date (not in the future).';

  @override
  String get sellerCabinetLicErrFutureDate =>
      'The status date can\'t be in the future.';

  @override
  String get sellerCabinetLicErrEvidenceInvalid =>
      'The certificate file is invalid. Upload another one.';

  @override
  String get sellerCabinetLicErrAiPending =>
      'The software is still reading. Please wait.';

  @override
  String get sellerCabinetLicErrVerificationPending =>
      'One of your certificates is already in review. Wait for the result.';

  @override
  String get sellerCabinetLicSent => 'Certificate sent for review.';

  @override
  String get sellerCabinetSendToReview => 'Send for review';

  @override
  String get sellerCabinetFileTooBig => 'The file is too large.';

  @override
  String sellerCabinetFileTooBigMb(String mb) {
    return 'The file is too large. It must be up to $mb MB.';
  }

  @override
  String get sellerCabinetFileTypeBad => 'This file type isn\'t accepted.';

  @override
  String get sellerCabinetAchLead =>
      'Add a positive result you reached at a stage of a case, with the document behind it.';

  @override
  String get sellerCabinetAchAdd => 'Add achievement';

  @override
  String get sellerCabinetAchAddTitle => 'New achievement';

  @override
  String get sellerCabinetAchEditTitle => 'New version of the achievement';

  @override
  String get sellerCabinetAchSent => 'Achievement sent for review.';

  @override
  String get sellerCabinetAchAdvocateOnly =>
      'This section is for advocate accounts only. Signed in as an advocate, you add your achievements here.';

  @override
  String get sellerCabinetAchEmptyTitle => 'No achievements yet';

  @override
  String get sellerCabinetAchEmptyText =>
      'Add a result from a pre-investigation check, inquiry, preliminary investigation or court. Once approved, it appears on your profile.';

  @override
  String get sellerCabinetAchEmptyFiltered =>
      'No achievements with this status';

  @override
  String get sellerCabinetSumApproved => 'Approved';

  @override
  String get sellerCabinetSumPending => 'In review';

  @override
  String get sellerCabinetSumTotal => 'Total';

  @override
  String get sellerCabinetAchStatusAi =>
      'Documents are being checked by software';

  @override
  String get sellerCabinetAchStatusPending => 'In Tezkor Himoya review';

  @override
  String get sellerCabinetAchStatusApproved => 'Approved';

  @override
  String get sellerCabinetAchStatusChanges => 'Needs rework';

  @override
  String get sellerCabinetAchStatusRejected => 'Rejected';

  @override
  String get sellerCabinetAchStatusSuperseded => 'Replaced by a newer version';

  @override
  String get sellerCabinetAchPendingKeeps =>
      'Until the new version is reviewed, the previous approved one stays on the profile.';

  @override
  String get sellerCabinetAchRevise => 'Create a new version';

  @override
  String get sellerCabinetAchNoCategory => 'No category';

  @override
  String get sellerCabinetAchAiManual =>
      'The software analysis wasn\'t done. An operator checks it by hand.';

  @override
  String get sellerCabinetAchIntroTitle => 'What counts as an achievement?';

  @override
  String get sellerCabinetAchIntroText =>
      'A full or partial positive result at a pre-investigation review, an inquiry, a preliminary investigation or in court: a claim granted, a charge or sentence reduced, an acquittal, and so on.';

  @override
  String get sellerCabinetAchStage => 'Case stage';

  @override
  String get sellerCabinetAchResult => 'Result';

  @override
  String get sellerCabinetAchCategory => 'Service category';

  @override
  String get sellerCabinetPickCategory => 'Choose a category';

  @override
  String get sellerCabinetAchDate => 'Result date';

  @override
  String get sellerCabinetAchDescription =>
      'Write exactly in what respect, on what and in what situation you reached the result';

  @override
  String get sellerCabinetAchDescriptionHint =>
      'For example: on appeal the charge was changed to a lighter article and the sentence was made conditional.';

  @override
  String get sellerCabinetAchNoPii =>
      'Don\'t include the client\'s name, phone, address or case number.';

  @override
  String get sellerCabinetAchProof => 'Basis document';

  @override
  String get sellerCabinetAchProofRule =>
      'The result must be reflected in a state body\'s decision or a court document. Otherwise the achievement isn\'t counted.';

  @override
  String get sellerCabinetAchPrivateNote =>
      'Documents are private: only you and the Tezkor Himoya reviewer see them.';

  @override
  String get sellerCabinetAchOwnerWarning =>
      'Uploading fake or artificially made documents can have negative consequences. Tezkor Himoya checks thoroughly, with strong software, that documents are authentic and were not made with artificial intelligence tools.';

  @override
  String get sellerCabinetAchIssueStage => 'Choose the case stage.';

  @override
  String get sellerCabinetAchIssueResult =>
      'Choose how complete the result was.';

  @override
  String get sellerCabinetAchIssueCategory => 'Choose a category.';

  @override
  String get sellerCabinetAchIssueDate => 'Pick a date (not in the future).';

  @override
  String sellerCabinetAchIssueDescription(int max, int min) {
    return 'The description must be $min–$max characters.';
  }

  @override
  String get sellerCabinetAchIssueUploading => 'Wait for the files to upload.';

  @override
  String get sellerCabinetAchIssueFileErrors =>
      'Re-upload or remove the files that failed.';

  @override
  String sellerCabinetAchIssueFiles(int n) {
    return 'Upload at least $n evidence file(s).';
  }

  @override
  String sellerCabinetAchIssueTooMany(int max) {
    return 'At most $max files.';
  }

  @override
  String get sellerCabinetAchErrFutureDate =>
      'The date can\'t be in the future.';

  @override
  String get sellerCabinetAchErrCategory =>
      'This category isn\'t active. Pick another one.';

  @override
  String get sellerCabinetAchErrEvidenceRequired =>
      'At least one evidence file is needed.';

  @override
  String get sellerCabinetAchErrEvidenceInvalid =>
      'One of the files is invalid. Remove it and upload again.';

  @override
  String get sellerCabinetAchErrRevisionPending =>
      'Another version of this achievement is already in review.';

  @override
  String get sellerCabinetAchErrNotFound =>
      'This achievement wasn\'t found. The list was refreshed.';

  @override
  String sellerCabinetAchTooManyFiles(int n) {
    return 'You can upload at most $n files.';
  }

  @override
  String sellerCabinetUpToMb(String mb) {
    return 'up to $mb MB each';
  }

  @override
  String get sellerCabinetFlowEvidence => 'Document';

  @override
  String get sellerCabinetFlowSubmission => 'Submitted';

  @override
  String get sellerCabinetFlowAi => 'Software check';

  @override
  String get sellerCabinetFlowOperator => 'Operator';

  @override
  String get sellerCabinetFlowPublic => 'On profile';

  @override
  String get sellerCabinetExpLead =>
      'Add each workplace separately. Tezkor Himoya checks every change.';

  @override
  String get sellerCabinetExpAdd => 'Add experience';

  @override
  String get sellerCabinetExpAddTitle => 'New experience';

  @override
  String get sellerCabinetExpEditTitle => 'Edit experience';

  @override
  String get sellerCabinetExpEditNote => 'The edit goes to a new review.';

  @override
  String get sellerCabinetExpVerifyNote =>
      'Your experience will be verified by Tezkor Himoya.';

  @override
  String get sellerCabinetExpEmptyTitle => 'No experience added yet';

  @override
  String get sellerCabinetExpEmptyText =>
      'Add your work experience for each area. Approved experience raises your price and rating.';

  @override
  String get sellerCabinetExpStatusApproved => 'Verified';

  @override
  String get sellerCabinetExpStatusPending => 'In review';

  @override
  String get sellerCabinetExpStatusRejected => 'Rejected';

  @override
  String get sellerCabinetExpStatusChanges => 'Changes requested';

  @override
  String get sellerCabinetExpStatusCancelled => 'Cancelled';

  @override
  String get sellerCabinetExpStatusSuperseded => 'Replaced';

  @override
  String sellerCabinetExpApprovedYears(String n) {
    return 'Verified · $n yr';
  }

  @override
  String get sellerCabinetHistoryOpen => 'History';

  @override
  String get sellerCabinetHistoryTitle => 'Record history';

  @override
  String get sellerCabinetHistoryVersions => 'Versions';

  @override
  String get sellerCabinetHistoryDecisions => 'Operator decisions';

  @override
  String get sellerCabinetHistoryNoVersions => 'No versions yet.';

  @override
  String get sellerCabinetHistoryNoDecisions => 'No decisions yet.';

  @override
  String get sellerCabinetHistoryApproved => 'Approved';

  @override
  String get sellerCabinetHistoryRejected => 'Rejected';

  @override
  String get sellerCabinetHistoryChanges => 'Changes requested';

  @override
  String get sellerCabinetHistoryDecision => 'Decision';

  @override
  String sellerCabinetVersionN(String n) {
    return 'Version $n';
  }

  @override
  String get sellerCabinetExpNow => 'present';

  @override
  String get sellerCabinetExpPendingKeeps =>
      'The new edit is under review; the verified details stay in force until then.';

  @override
  String get sellerCabinetExpCancelPending => 'Cancel review';

  @override
  String get sellerCabinetExpCancelled =>
      'The edit under review was cancelled.';

  @override
  String get sellerCabinetExpFixAndResend => 'Fix and send again';

  @override
  String get sellerCabinetExpCategory => 'Category';

  @override
  String get sellerCabinetCategoryLocked =>
      'The category can\'t be changed when editing.';

  @override
  String get sellerCabinetSubcategory => 'Subcategory (optional)';

  @override
  String get sellerCabinetAnySubcategory => 'Whole category';

  @override
  String get sellerCabinetWorkplace => 'Workplace';

  @override
  String get sellerCabinetWorkplaceHint => 'E.g. “Adolat” law office';

  @override
  String sellerCabinetPositionN(int n) {
    return 'Position $n';
  }

  @override
  String get sellerCabinetPosition => 'Position';

  @override
  String get sellerCabinetPositionHint => 'E.g. Advocate';

  @override
  String get sellerCabinetStartedAt => 'Started';

  @override
  String get sellerCabinetEndedAt => 'Ended';

  @override
  String get sellerCabinetIsCurrent => 'I still work here';

  @override
  String get sellerCabinetDuties => 'Duties';

  @override
  String get sellerCabinetDutiesHint => 'What you did in this position';

  @override
  String get sellerCabinetAddPosition => 'Add another position';

  @override
  String get sellerCabinetExpDescription => 'Describe your experience';

  @override
  String get sellerCabinetExpDescriptionHint =>
      'For example: since 2018 I have handled family disputes at the “Adolat” law office. I have represented clients at first instance and on appeal in divorce, alimony and property-division cases.';

  @override
  String get sellerCabinetEvidenceTitle => 'Supporting files';

  @override
  String get sellerCabinetEvidenceHint =>
      'PDF, JPG, PNG, WEBP, DOC, DOCX · up to 20 MB';

  @override
  String sellerCabinetExpFileType(String name) {
    return '“$name” can\'t be accepted. Upload PDF, DOC, DOCX, JPG, PNG or WEBP.';
  }

  @override
  String sellerCabinetExpFileBig(String name) {
    return '“$name” is larger than 20 MB.';
  }

  @override
  String get sellerCabinetExpIssueWorkplace => 'Enter the workplace';

  @override
  String get sellerCabinetExpIssuePosition => 'Enter the position';

  @override
  String get sellerCabinetExpIssueStarted =>
      'Enter the start date (not in the future)';

  @override
  String get sellerCabinetExpIssueEnded =>
      'The end date must be after the start and not after today';

  @override
  String sellerCabinetExpIssueDescription(int n) {
    return 'At least $n characters';
  }

  @override
  String get sellerCabinetExpErrCategory =>
      'This category can\'t be chosen. Pick another category.';

  @override
  String get sellerCabinetExpErrSubcategory =>
      'This subcategory can\'t be chosen. Pick the subcategory again.';

  @override
  String get sellerCabinetExpErrRevisionPending =>
      'An edit of this experience is already under review';

  @override
  String get sellerCabinetExpErrPositions => 'Enter at least one position.';

  @override
  String get sellerCabinetExpErrKindMismatch =>
      'This edit doesn\'t match the kind of experience record. Reload the page and try again.';

  @override
  String get sellerCabinetExpErrEvidenceNotFound =>
      'File not found. Please upload it again.';

  @override
  String get sellerCabinetExpErrCategoryRequired => 'Choose a category.';

  @override
  String get sellerCabinetExpSent => 'Sent for review.';

  @override
  String get sellerCabinetExpNoCategory => 'Category';

  @override
  String get sellerCabinetExpTabCategory => 'As an advocate';

  @override
  String get sellerCabinetExpTabPre => 'Before advocacy';

  @override
  String get sellerCabinetPreLead =>
      'Where you worked before becoming an advocate: one record per organization, with several positions. It doesn\'t count toward advocate tenure and is kept apart from category experience.';

  @override
  String get sellerCabinetPreAdd => 'Add organization';

  @override
  String get sellerCabinetPreAddTitle => 'Workplace before advocate status';

  @override
  String get sellerCabinetPreEditTitle => 'Edit workplace';

  @override
  String get sellerCabinetPreEmptyTitle => 'No workplaces yet';

  @override
  String get sellerCabinetPreEmptyText =>
      'Add your positions at a public body or a private company. Both count, and Tezkor Himoya verifies them.';

  @override
  String get sellerCabinetPreVerifyNote =>
      'Tezkor Himoya verifies the record; documents are never published.';

  @override
  String get sellerCabinetPreWorkplace => 'Organization name';

  @override
  String get sellerCabinetPreWorkplaceHint =>
      'E.g. Tashkent City Prosecutor\'s Office or Artel LLC';

  @override
  String get sellerCabinetPreOrg => 'Organization';

  @override
  String get sellerCabinetPaFamily => 'Family & marriage';

  @override
  String get sellerCabinetPaFamilyDivorce => 'Divorce';

  @override
  String get sellerCabinetPaFamilyAlimony => 'Alimony recovery';

  @override
  String get sellerCabinetPaFamilyAlimonyChange =>
      'Changing the alimony amount';

  @override
  String get sellerCabinetPaFamilyChildResidence =>
      'Determining the child\'s place of residence';

  @override
  String get sellerCabinetPaFamilyParentalRights =>
      'Establishing parental rights';

  @override
  String get sellerCabinetPaFamilyParentalRightsDeprivation =>
      'Deprivation of parental rights';

  @override
  String get sellerCabinetPaFamilyParentalRightsRestoration =>
      'Restoration of parental rights';

  @override
  String get sellerCabinetPaFamilyChildVisitation =>
      'Establishing child visitation arrangements';

  @override
  String get sellerCabinetPaFamilyMarriageContract => 'Marriage contract';

  @override
  String get sellerCabinetPaFamilyPropertyDivision =>
      'Division of marital property';

  @override
  String get sellerCabinetPaFamilyPaternity => 'Establishing paternity';

  @override
  String get sellerCabinetPaRealestate => 'Housing & real estate';

  @override
  String get sellerCabinetPaRealestatePurchaseDueDiligence =>
      'Legal due diligence for buying/selling a home';

  @override
  String get sellerCabinetPaRealestateDocumentReview =>
      'Reviewing real estate documents';

  @override
  String get sellerCabinetPaRealestateOwnershipRecognition =>
      'Recognition of property ownership';

  @override
  String get sellerCabinetPaRealestateHousingDisputes => 'Housing disputes';

  @override
  String get sellerCabinetPaRealestateEviction => 'Eviction';

  @override
  String get sellerCabinetPaRealestateMoveIn => 'Granting occupancy';

  @override
  String get sellerCabinetPaRealestateLeaseContract => 'Lease contract';

  @override
  String get sellerCabinetPaRealestateLeaseDisputes => 'Lease disputes';

  @override
  String get sellerCabinetPaRealestateLandPlot => 'Land plot matters';

  @override
  String get sellerCabinetPaRealestateConstruction =>
      'Construction-related legal matters';

  @override
  String get sellerCabinetPaRealestateInherited => 'Inherited real estate';

  @override
  String get sellerCabinetPaRealestateDivision => 'Division of real estate';

  @override
  String get sellerCabinetPaDebt => 'Debt, money & recovery';

  @override
  String get sellerCabinetPaDebtRepayment => 'Debt repayment';

  @override
  String get sellerCabinetPaDebtReceiptRecovery =>
      'Recovery of money under a receipt';

  @override
  String get sellerCabinetPaDebtLoanContract => 'Loan contract';

  @override
  String get sellerCabinetPaDebtCourtRecovery =>
      'Recovery of money through the court';

  @override
  String get sellerCabinetPaDebtDamageCompensation => 'Damage compensation';

  @override
  String get sellerCabinetPaDebtPenaltyRecovery =>
      'Recovery of penalties and fines';

  @override
  String get sellerCabinetPaDebtUnjustEnrichment => 'Unjust enrichment';

  @override
  String get sellerCabinetPaDebtCreditDisputes => 'Credit disputes';

  @override
  String get sellerCabinetPaDebtBankDisputes => 'Disputes with banks';

  @override
  String get sellerCabinetPaDebtJudgmentEnforcement =>
      'Enforcement of a court judgment';

  @override
  String get sellerCabinetPaCourt => 'Court & disputes';

  @override
  String get sellerCabinetPaCourtClaimDrafting =>
      'Drafting a statement of claim';

  @override
  String get sellerCabinetPaCourtRepresentation => 'Representation in court';

  @override
  String get sellerCabinetPaCourtComplaint => 'Complaint to the court';

  @override
  String get sellerCabinetPaCourtAppeal => 'Appeal';

  @override
  String get sellerCabinetPaCourtCassation => 'Cassation';

  @override
  String get sellerCabinetPaCourtJudgmentReview => 'Review of a court judgment';

  @override
  String get sellerCabinetPaCourtEvidencePreparation => 'Preparing evidence';

  @override
  String get sellerCabinetPaCourtDocumentFiling =>
      'Filing documents with the court';

  @override
  String get sellerCabinetPaCourtLawyerParticipation =>
      'Ensuring a lawyer\'s participation in court';

  @override
  String get sellerCabinetPaCriminal => 'Criminal cases';

  @override
  String get sellerCabinetPaCriminalLawyer => 'Lawyer for a criminal case';

  @override
  String get sellerCabinetPaCriminalDefenseCounsel =>
      'Engaging a defense counsel';

  @override
  String get sellerCabinetPaCriminalInvestigationLawyer =>
      'Ensuring a lawyer\'s participation in the investigation';

  @override
  String get sellerCabinetPaCriminalInterrogationLawyer =>
      'Lawyer at interrogation';

  @override
  String get sellerCabinetPaCriminalDetention =>
      'Matters related to arrest and detention';

  @override
  String get sellerCabinetPaCriminalComplaint => 'Complaint in a criminal case';

  @override
  String get sellerCabinetPaCriminalVictimProtection =>
      'Protecting the victim\'s interests';

  @override
  String get sellerCabinetPaCriminalAppeal => 'Appeal';

  @override
  String get sellerCabinetPaCriminalCassation => 'Cassation';

  @override
  String get sellerCabinetPaCriminalDocumentAnalysis =>
      'Analysis of criminal case documents';

  @override
  String get sellerCabinetPaAdministrative => 'Administrative cases';

  @override
  String get sellerCabinetPaAdministrativeReportAssistance =>
      'Assistance with an administrative report';

  @override
  String get sellerCabinetPaAdministrativeFine => 'Administrative fine';

  @override
  String get sellerCabinetPaAdministrativeLawyer =>
      'Lawyer for an administrative case';

  @override
  String get sellerCabinetPaAdministrativeDecisionAppeal =>
      'Appeal against a state body\'s decision';

  @override
  String get sellerCabinetPaAdministrativeTraffic =>
      'Cases related to traffic rules';

  @override
  String get sellerCabinetPaAdministrativeCourtApplication =>
      'Application to the administrative court';

  @override
  String get sellerCabinetPaAdministrativeAppeal =>
      'Appeal in an administrative case';

  @override
  String get sellerCabinetPaLabor => 'Labor law';

  @override
  String get sellerCabinetPaLaborOnboardingDocuments =>
      'Employment onboarding documents';

  @override
  String get sellerCabinetPaLaborEmploymentContract => 'Employment contract';

  @override
  String get sellerCabinetPaLaborDismissalDispute => 'Dismissal dispute';

  @override
  String get sellerCabinetPaLaborWageRecovery => 'Recovery of wages';

  @override
  String get sellerCabinetPaLaborReinstatement => 'Reinstatement at work';

  @override
  String get sellerCabinetPaLaborLeave => 'Labor leave';

  @override
  String get sellerCabinetPaLaborDispute => 'Labor dispute';

  @override
  String get sellerCabinetPaLaborMaterialDamage => 'Material damage';

  @override
  String get sellerCabinetPaLaborEmployeeDispute => 'Dispute with an employee';

  @override
  String get sellerCabinetPaLaborEmployerProtection =>
      'Protecting the employer\'s rights';

  @override
  String get sellerCabinetPaCompany => 'Business setup & company';

  @override
  String get sellerCabinetPaCompanyFormation => 'Company formation';

  @override
  String get sellerCabinetPaCompanyFoundingDocuments => 'Founding documents';

  @override
  String get sellerCabinetPaCompanyCharterDrafting => 'Drafting the charter';

  @override
  String get sellerCabinetPaCompanyReorganization => 'Company reorganization';

  @override
  String get sellerCabinetPaCompanyLiquidation => 'Company liquidation';

  @override
  String get sellerCabinetPaCompanyFoundersAgreement =>
      'Agreement between founders';

  @override
  String get sellerCabinetPaCompanyShareTransfer => 'Sale/transfer of a share';

  @override
  String get sellerCabinetPaContracts => 'Contracts';

  @override
  String get sellerCabinetPaContractsDrafting => 'Concluding a contract';

  @override
  String get sellerCabinetPaContractsReview => 'Contract review';

  @override
  String get sellerCabinetPaContractsAmendment => 'Amending a contract';

  @override
  String get sellerCabinetPaContractsTermination => 'Contract termination';

  @override
  String get sellerCabinetPaContractsService => 'Service contract';

  @override
  String get sellerCabinetPaContractsLease => 'Lease contract';

  @override
  String get sellerCabinetPaContractsSalePurchase =>
      'Sale and purchase contract';

  @override
  String get sellerCabinetPaContractsSupply => 'Supply contract';

  @override
  String get sellerCabinetPaContractsLoan => 'Loan contract';

  @override
  String get sellerCabinetPaContractsEmployment => 'Employment contract';

  @override
  String get sellerCabinetPaContractsPartnership => 'Partnership contract';

  @override
  String get sellerCabinetPaContractsNda => 'NDA / confidentiality agreement';

  @override
  String get sellerCabinetPaContractsPublicOffer => 'Public offer';

  @override
  String get sellerCabinetPaTax => 'Tax & customs';

  @override
  String get sellerCabinetPaTaxConsultation => 'Tax consultation';

  @override
  String get sellerCabinetPaTaxDisputes => 'Tax disputes';

  @override
  String get sellerCabinetPaTaxAuditAssistance =>
      'Legal assistance with a tax audit';

  @override
  String get sellerCabinetPaTaxDebt => 'Tax debt';

  @override
  String get sellerCabinetPaTaxDecisionAppeal =>
      'Appeal against a tax authority\'s decision';

  @override
  String get sellerCabinetPaTaxCustoms => 'Customs matters';

  @override
  String get sellerCabinetPaTaxCustomsDisputes => 'Customs disputes';

  @override
  String get sellerCabinetPaTaxImportExport =>
      'Legal assistance with import/export';

  @override
  String get sellerCabinetPaDocuments => 'Documents & applications';

  @override
  String get sellerCabinetPaDocumentsApplication => 'Drafting an application';

  @override
  String get sellerCabinetPaDocumentsComplaint => 'Drafting a complaint';

  @override
  String get sellerCabinetPaDocumentsStatementOfClaim => 'Statement of claim';

  @override
  String get sellerCabinetPaDocumentsPowerOfAttorney => 'Power of attorney';

  @override
  String get sellerCabinetPaDocumentsDemandLetter => 'Demand letter';

  @override
  String get sellerCabinetPaDocumentsExplanatoryNote => 'Explanatory note';

  @override
  String get sellerCabinetPaDocumentsOfficialLetter => 'Official letter';

  @override
  String get sellerCabinetPaDocumentsContract => 'Contract';

  @override
  String get sellerCabinetPaDocumentsLegalOpinion => 'Legal opinion';

  @override
  String get sellerCabinetPaDocumentsLegalReview =>
      'Legal review of a document';

  @override
  String get sellerCabinetPaGovDisputes => 'Disputes with state bodies';

  @override
  String get sellerCabinetPaGovDisputesApplication =>
      'Application to a state body';

  @override
  String get sellerCabinetPaGovDisputesDecisionAppeal =>
      'Appeal against a state body\'s decision';

  @override
  String get sellerCabinetPaGovDisputesRefusalAppeal =>
      'Appeal against a refusal';

  @override
  String get sellerCabinetPaGovDisputesAdministrativeMatters =>
      'Administrative matters';

  @override
  String get sellerCabinetPaGovDisputesPublicServices =>
      'Legal assistance in accessing public services';

  @override
  String get sellerCabinetPaGovDisputesOfficialActionAppeal =>
      'Appeal against an official\'s action or inaction';

  @override
  String get sellerCabinetPaInheritance => 'Inheritance';

  @override
  String get sellerCabinetPaInheritanceAcceptance =>
      'Acceptance of inheritance';

  @override
  String get sellerCabinetPaInheritanceRightsFormalization =>
      'Formalizing inheritance rights';

  @override
  String get sellerCabinetPaInheritanceDeadlineRestoration =>
      'Restoring the inheritance deadline';

  @override
  String get sellerCabinetPaInheritanceDivision => 'Division of inheritance';

  @override
  String get sellerCabinetPaInheritanceHousing => 'Inherited housing';

  @override
  String get sellerCabinetPaInheritanceDispute => 'Inheritance dispute';

  @override
  String get sellerCabinetPaInheritanceWill => 'Will';

  @override
  String get sellerCabinetPaInheritanceWillRevocation =>
      'Revocation/amendment of a will';

  @override
  String get sellerCabinetPaInheritanceRenunciation =>
      'Renunciation of inheritance';

  @override
  String get sellerCabinetPaConsumer => 'Damages & consumer rights';

  @override
  String get sellerCabinetPaConsumerRightsProtection =>
      'Consumer rights protection';

  @override
  String get sellerCabinetPaConsumerDefectiveGoods => 'Defective goods';

  @override
  String get sellerCabinetPaConsumerPoorService => 'Poor-quality service';

  @override
  String get sellerCabinetPaConsumerRefund => 'Refund';

  @override
  String get sellerCabinetPaConsumerWarrantyDispute => 'Warranty dispute';

  @override
  String get sellerCabinetPaConsumerMoralDamage => 'Moral damage';

  @override
  String get sellerCabinetPaConsumerMaterialDamage => 'Material damage';

  @override
  String get sellerCabinetPaConsumerTrafficAccidentDamage =>
      'Damage from a traffic accident';

  @override
  String get sellerCabinetPaConsumerInsuranceDispute =>
      'Insurance payout dispute';

  @override
  String get sellerCabinetPaBusinessProtection =>
      'Entrepreneurship & business protection';

  @override
  String get sellerCabinetPaBusinessProtectionDisputes => 'Business disputes';

  @override
  String get sellerCabinetPaBusinessProtectionPartnerDispute =>
      'Dispute between partners';

  @override
  String get sellerCabinetPaBusinessProtectionReceivables =>
      'Accounts receivable';

  @override
  String get sellerCabinetPaBusinessProtectionCreditors =>
      'Relations with creditors';

  @override
  String get sellerCabinetPaBusinessProtectionCourtDefense =>
      'Defending the company in court';

  @override
  String get sellerCabinetPaBusinessProtectionCounterpartyCheck =>
      'Counterparty due diligence';

  @override
  String get sellerCabinetPaBusinessProtectionRiskAssessment =>
      'Legal assessment of business risks';

  @override
  String get sellerCabinetPaBusinessProtectionInspectionPreparation =>
      'Preparation for inspections';

  @override
  String get sellerCabinetPaBusinessProtectionOngoingLegalService =>
      'Ongoing legal services for a business';

  @override
  String get sellerCabinetPaIp => 'Brand, IP & internet';

  @override
  String get sellerCabinetPaIpTrademarkRegistration => 'Trademark registration';

  @override
  String get sellerCabinetPaIpBrandProtection => 'Brand protection';

  @override
  String get sellerCabinetPaIpCopyright => 'Copyright';

  @override
  String get sellerCabinetPaIpDisputes => 'Intellectual property disputes';

  @override
  String get sellerCabinetPaIpOnlineInfringement => 'Online infringement';

  @override
  String get sellerCabinetPaIpContentRights => 'Content rights';

  @override
  String get sellerCabinetPaIpDomainName => 'Domain name matters';

  @override
  String get sellerCabinetPaIpLicensing => 'Licensing';

  @override
  String get sellerCabinetPaMigration => 'Abroad, visa & migration';

  @override
  String get sellerCabinetPaMigrationVisa => 'Visa matters';

  @override
  String get sellerCabinetPaMigrationMatters => 'Migration matters';

  @override
  String get sellerCabinetPaMigrationWorkAbroad => 'Working abroad';

  @override
  String get sellerCabinetPaMigrationForeignCitizensRights =>
      'Rights of foreign citizens in Uzbekistan';

  @override
  String get sellerCabinetPaMigrationForeignCompanies => 'Foreign companies';

  @override
  String get sellerCabinetPaMigrationInternationalContracts =>
      'International contracts';

  @override
  String get sellerCabinetPaMigrationDocumentsAbroad =>
      'Legal assistance with documents abroad';

  @override
  String get sellerCabinetCatFamily => 'Family and marriage';

  @override
  String get sellerCabinetCatHousing => 'Housing and real estate';

  @override
  String get sellerCabinetCatDebt => 'Debts, money and recovery';

  @override
  String get sellerCabinetCatCourts => 'Courts and disputes';

  @override
  String get sellerCabinetCatCriminal => 'Criminal cases';

  @override
  String get sellerCabinetCatAdministrative => 'Administrative cases';

  @override
  String get sellerCabinetCatLabour => 'Employment law';

  @override
  String get sellerCabinetCatBusinessStart => 'Starting a business';

  @override
  String get sellerCabinetCatContracts => 'Contracts';

  @override
  String get sellerCabinetCatTax => 'Tax and customs';

  @override
  String get sellerCabinetCatPapers => 'Documents and applications';

  @override
  String get sellerCabinetCatStateDisputes => 'Disputes with state bodies';

  @override
  String get sellerCabinetCatInheritance => 'Inheritance';

  @override
  String get sellerCabinetCatConsumer => 'Damages and consumer rights';

  @override
  String get sellerCabinetCatBusinessProtection => 'Business protection';

  @override
  String get sellerCabinetCatIntellectual => 'Brands, IP and the internet';

  @override
  String get sellerCabinetCatMigration => 'Abroad, visas and migration';

  @override
  String get sellerCabinetCatEconomy => 'Economy, business and debt';

  @override
  String get sellerCabinetCatDocCriminal => 'Criminal';

  @override
  String get sellerCabinetCatDocAdministrative => 'Administrative';

  @override
  String get sellerCabinetOpenWebsite => 'Open the website';

  @override
  String get sellerCabinetRatingTitle => 'Your rating';

  @override
  String get sellerCabinetRatingExperience => 'Verified experience';

  @override
  String get sellerCabinetQuickSchedule => 'Schedule';

  @override
  String get sellerCabinetQuickLicense => 'Certificate';

  @override
  String get sellerCabinetQuickAchievements => 'Achievements';

  @override
  String get sellerCabinetQuickExperience => 'Experience';

  @override
  String get sellerCabinetStatAdvocacy => 'Advocacy experience';

  @override
  String get sellerCabinetServiceMore => 'More actions';

  @override
  String get sellerCabinetDayShortMon => 'Mo';

  @override
  String get sellerCabinetDayShortTue => 'Tu';

  @override
  String get sellerCabinetDayShortWed => 'We';

  @override
  String get sellerCabinetDayShortThu => 'Th';

  @override
  String get sellerCabinetDayShortFri => 'Fr';

  @override
  String get sellerCabinetDayShortSat => 'Sa';

  @override
  String get sellerCabinetDayShortSun => 'Su';

  @override
  String sellerCabinetWorkDaysCount(int n) {
    return '$n working days a week';
  }

  @override
  String get sellerCabinetDlManualTitle => 'Regular order';

  @override
  String get sellerCabinetDlAutoTitle => 'Order from Tezkor Himoya';

  @override
  String get sellerCabinetDlSosTitle => 'SOS';

  @override
  String get sellerCabinetAllDayTitle => 'Available 24/7';

  @override
  String get sellerCabinetAllDayText =>
      'You take orders every day, around the clock';

  @override
  String get sellerCabinetBenefitsTitle => 'Why set working hours';

  @override
  String get sellerCabinetBenefitSeeTitle => 'Clients see your hours';

  @override
  String get sellerCabinetBenefitSeeText =>
      'A client who orders outside your hours knows in advance when you will reply.';

  @override
  String get sellerCabinetBenefitClockTitle =>
      'Deadlines count only in working hours';

  @override
  String get sellerCabinetBenefitClockText =>
      'If an order arrives at night, the contact deadline starts when your working day begins.';

  @override
  String get sellerCabinetBenefitClockAllDay =>
      '24/7 is on, so the deadline counts at any time of day.';

  @override
  String get sellerCabinetBenefitOrdersTitle => 'Orders follow your schedule';

  @override
  String get sellerCabinetBenefitOrdersText =>
      'Matching orders are sent with your working hours in mind.';

  @override
  String get sellerCabinetAllDayShort => '24/7, every day';

  @override
  String get sellerCabinetContactTitle => 'Response time';

  @override
  String get sellerCabinetContactQuestion =>
      'When an order is placed with you, how soon can you contact the client?';

  @override
  String get sellerCabinetContactLimit => '30 minutes at most.';

  @override
  String get sellerClientsTitle => 'My clients';

  @override
  String get sellerClientsSearchHints =>
      'Search by name or phone\nName or phone\nSearch';

  @override
  String get sellerClientsFilterActive => 'Active';

  @override
  String get sellerClientsFilterRecent => 'Recent';

  @override
  String sellerClientsCases(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n cases',
      one: '$n case',
    );
    return '$_temp0';
  }

  @override
  String sellerClientsOrders(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n orders',
      one: '$n order',
    );
    return '$_temp0';
  }

  @override
  String sellerClientsActive(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n active cases',
      one: '$n active case',
    );
    return '$_temp0';
  }

  @override
  String sellerClientsChats(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n chats',
      one: '$n chat',
    );
    return '$_temp0';
  }

  @override
  String sellerClientsPayments(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n payments',
      one: '$n payment',
    );
    return '$_temp0';
  }

  @override
  String get sellerClientsManualTag => 'Added manually';

  @override
  String get sellerClientsPhoneLocked => 'Phone opens after payment';

  @override
  String get sellerClientsPhoneHidden => 'Phone hidden';

  @override
  String sellerClientsLastActive(String date) {
    return 'Last active: $date';
  }

  @override
  String get sellerClientsAdd => 'Add client';

  @override
  String get sellerClientsEmptyTitle => 'No clients yet';

  @override
  String get sellerClientsEmptyText =>
      'Clients appear here once you take on cases. You can also add clients from outside Tezkor Himoya yourself.';

  @override
  String get sellerClientsEmptyActive => 'No clients with active cases';

  @override
  String get sellerClientsEmptyRecent => 'No recent activity';

  @override
  String get sellerClientsNoResults => 'No clients match this search';

  @override
  String get sellerClientsLocked =>
      'The client base opens once your account is verified.';

  @override
  String get sellerClientsVerify => 'Get verified';

  @override
  String get sellerClientsAdded => 'Client added';

  @override
  String get sellerClientsNoName => 'Client';

  @override
  String get sellerClientsDetailTitle => 'Client card';

  @override
  String sellerClientsSince(String date) {
    return 'Client since $date';
  }

  @override
  String get sellerClientsOwnBase => 'From your own base';

  @override
  String get sellerClientsOpenChat => 'Open private chat';

  @override
  String sellerClientsChatFor(String title) {
    return 'Private chat: $title';
  }

  @override
  String sellerClientsChatNumber(int n) {
    return 'Private chat $n';
  }

  @override
  String get sellerClientsChatsCaption => 'Private chats';

  @override
  String get sellerClientsRequestDoc => 'Request a document';

  @override
  String get sellerClientsTabHistory => 'History';

  @override
  String get sellerClientsTabCases => 'Cases';

  @override
  String get sellerClientsTabOrders => 'Orders';

  @override
  String get sellerClientsTabPayments => 'Payments';

  @override
  String get sellerClientsTabDocuments => 'Documents';

  @override
  String get sellerClientsTabEmpty => 'Nothing yet';

  @override
  String sellerClientsDeadline(String date) {
    return 'Deadline: $date';
  }

  @override
  String get sellerClientsNotFound => 'No work with this client was found.';

  @override
  String get sellerClientsNotes => 'Note';

  @override
  String get sellerClientsEventOrder => 'Order';

  @override
  String get sellerClientsEventCase => 'Case';

  @override
  String get sellerClientsEventChat => 'Private chat';

  @override
  String get sellerClientsEventAdded => 'Client added';

  @override
  String get sellerClientsEventOther => 'Event';

  @override
  String get sellerClientsPayPaid => 'Paid';

  @override
  String get sellerClientsPayPending => 'Pending';

  @override
  String get sellerClientsPayProcessing => 'Processing';

  @override
  String get sellerClientsPayFailed => 'Failed';

  @override
  String get sellerClientsPayCancelled => 'Cancelled';

  @override
  String get sellerClientsPayRefunded => 'Refunded';

  @override
  String get sellerClientsPayPartlyRefunded => 'Partially refunded';

  @override
  String get sellerClientsPayExpired => 'Expired';

  @override
  String get sellerClientsPayUnpaid => 'Unpaid';

  @override
  String get sellerClientsPayTelegram => 'Via Telegram';

  @override
  String get sellerClientsFormTitle => 'New client';

  @override
  String get sellerClientsFormClient => 'Client';

  @override
  String get sellerClientsFormParties => 'Parties';

  @override
  String get sellerClientsFormOptional =>
      'Only the full name is required; the other fields are optional.';

  @override
  String get sellerClientsName => 'Full name';

  @override
  String get sellerClientsNameHint => 'For example, Aziz Karimov';

  @override
  String get sellerClientsNameHintShort => 'Aziz Karimov';

  @override
  String get sellerClientsNameShort =>
      'The name must be at least 2 letters long';

  @override
  String get sellerClientsPhone => 'Phone';

  @override
  String get sellerClientsPinfl => 'PINFL';

  @override
  String get sellerClientsPinflHint => '14 digits';

  @override
  String get sellerClientsPinflInvalid => 'A PINFL has 14 digits';

  @override
  String get sellerClientsCompany => 'Company';

  @override
  String get sellerClientsCompanyHint => 'Organisation name';

  @override
  String get sellerClientsOpponents => 'Counterparties';

  @override
  String get sellerClientsRepresentatives => 'Representatives';

  @override
  String get sellerClientsValueHint => 'Name or organisation';

  @override
  String get sellerClientsValuesNote =>
      'Several of them? Add them one by one or separate them with commas.';

  @override
  String sellerClientsValueRemove(String value) {
    return '$value: remove';
  }

  @override
  String get sellerClientsNotesHint => 'A short note about the client';

  @override
  String get sellerClientsSaveError => 'Client not saved';

  @override
  String get sellerClientsCaseLabel => 'CASE';

  @override
  String get sellerClientsActiveTitle => 'Active orders';

  @override
  String sellerClientsActiveCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n active orders',
      one: '$n active order',
    );
    return '$_temp0';
  }

  @override
  String get sellerClientsServicesTitle => 'Purchased services';

  @override
  String get sellerClientsPaidTotal => 'Total paid';

  @override
  String sellerClientsPendingSum(String amount) {
    return 'Pending: $amount';
  }

  @override
  String get sellerClientsPayKindAdvance => 'Advance';

  @override
  String get sellerClientsPayKindFull => 'Full payment';

  @override
  String get sellerClientsPayKindExtra => 'Extra payment';

  @override
  String get sellerClientsPayKindExtension => 'Time extension';

  @override
  String get sellerClientsChecklistTitle => 'Checklist';

  @override
  String sellerClientsChecklistProgress(int done, int total) {
    return '$done of $total done';
  }

  @override
  String get sellerClientsStageFirst => 'First stage';

  @override
  String get sellerClientsStageLast => 'Final stage';

  @override
  String get sellerClientsCheckRequired => 'Required';

  @override
  String get sellerClientsCheckNeedComment => 'Comment needed';

  @override
  String get sellerClientsCheckNeedFile => 'File needed';

  @override
  String get sellerClientsCheckNeedImage => 'Photo needed';

  @override
  String get sellerClientsCheckSkipped => 'Skipped with a reason';

  @override
  String get sellerClientsCheckUploadHint =>
      'Attach the file on the order page.';

  @override
  String get sellerClientsCheckMarkDone => 'Mark as done';

  @override
  String get sellerClientsCheckUnmark => 'Remove the mark';

  @override
  String get sellerClientsCheckOpenOrder => 'Open on the order page';

  @override
  String get sellerClientsChecklistLater =>
      'The checklist appears here once the work starts.';

  @override
  String get sellerClientsChecklistPaused =>
      'A cancellation request is under review. The items cannot be changed for now.';

  @override
  String get sellerClientsChecklistError => 'The checklist did not load';

  @override
  String get sellerClientsCheckSaveError =>
      'The item was not saved. Try again.';

  @override
  String get sellerClientsCheckCommentLead =>
      'This item needs a comment. Briefly write what was done.';

  @override
  String get sellerClientsCheckCommentHint =>
      'For example, the contract was checked';

  @override
  String get sellerClientsCheckCommentEmpty => 'Write a comment';

  @override
  String get sellerClientsStateAnswer => 'Waiting for your answer';

  @override
  String get sellerClientsStatePayment => 'Waiting for the client\'s payment';

  @override
  String get sellerClientsStateStart => 'Ready to start';

  @override
  String get sellerClientsStateWork => 'In progress';

  @override
  String get sellerClientsStatePaused => 'Waiting for an extra payment';

  @override
  String get sellerClientsStateReview => 'Cancellation under review';

  @override
  String get sellerClientsOrderOpen => 'Open order';

  @override
  String get sellerClientsOrderChat => 'Open chat';

  @override
  String get sellerClientsOrdersError => 'The orders did not load';

  @override
  String get sellerClientsFiles => 'Files';

  @override
  String get sellerClientsFilesLater =>
      'The client folder is not ready yet. My files is open.';

  @override
  String get sellerClientsFormHeroLead =>
      'Add a client from outside Tezkor Himoya to your base.';

  @override
  String sellerClientsOrderedOn(String date) {
    return 'Ordered on $date';
  }

  @override
  String sellerClientsDocumentsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n documents',
      one: '$n document',
    );
    return '$_temp0';
  }

  @override
  String sellerClientsEventsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n entries',
      one: '$n entry',
    );
    return '$_temp0';
  }

  @override
  String get sellerClientsGoChat => 'Go to chat';

  @override
  String get sellerClientsGoFiles => 'Go to files';

  @override
  String get sellerClientsHubWorks => 'Client\'s cases';

  @override
  String get sellerClientsHubChecklist => 'Checklist';

  @override
  String get sellerClientsHubPayments => 'Payments and history';

  @override
  String get sellerClientsHubEmpty => 'None yet';

  @override
  String sellerClientsHubActive(int count) {
    return '$count active';
  }

  @override
  String get sellerClientsPickChat => 'Which chat to open?';

  @override
  String get sellerClientsHubEmptyWorks => 'No work with this client yet.';

  @override
  String get sellerClientsHubEmptyChecklist =>
      'No active work. The checklist appears in an active order.';

  @override
  String get sellerClientsHubEmptyPayments => 'No payments or events yet.';

  @override
  String get sellerClientsPassportFill => 'Fill from passport';

  @override
  String get sellerClientsPassportFillLead =>
      'Point the camera at a passport or ID card. The name and PINFL fill in by themselves.';

  @override
  String get sellerClientsPassportFilled =>
      'Name and PINFL taken from the document';

  @override
  String get sellerClientsPassportAgain => 'Scan again';

  @override
  String get sellerClientsPassportTitle => 'Passport or ID card';

  @override
  String get sellerClientsPassportHint =>
      'Place the document in the frame. The bottom «<<<» lines should sit inside the dashed area.';

  @override
  String get sellerClientsPassportReading => 'Reading… Hold the phone still';

  @override
  String get sellerClientsPassportDone => 'Done';

  @override
  String get sellerClientsPassportTorch => 'Flashlight';

  @override
  String get sellerClientsPassportSheetTitle => 'Read from the document';

  @override
  String get sellerClientsPassportSheetLead =>
      'Check them. If they are right, put them in the form.';

  @override
  String get sellerClientsPassportApply => 'Put in the form';

  @override
  String get sellerClientsPassportReplace =>
      'The name and PINFL already in the form will be replaced.';

  @override
  String get sellerClientsPassportBirth => 'Date of birth';

  @override
  String get sellerClientsPassportDocument => 'Document';

  @override
  String get sellerClientsPassportKindPassport => 'Passport';

  @override
  String get sellerClientsPassportKindId => 'ID card';

  @override
  String get sellerClientsPassportNoPinfl =>
      'No PINFL on this document. Enter it by hand.';

  @override
  String get sellerClientsPassportExpired => 'The document has expired.';

  @override
  String get sellerClientsPassportNotSaved =>
      'The document number and date of birth are not saved. They are only for checking.';

  @override
  String get sellerClientsPassportCameraTitle => 'No camera access';

  @override
  String get sellerClientsPassportCameraLead =>
      'To read a passport, allow Tezkor Himoya to use the camera in Settings.';

  @override
  String get sellerClientsPassportOpenSettings => 'Open Settings';

  @override
  String get sellerClientsPassportFailed =>
      'Couldn\'t open the camera. Try again.';

  @override
  String get sellerClientsHubFilesLead => 'Client folder';

  @override
  String get sellerClientsHubTasks => 'Tasks';

  @override
  String get sellerClientsHubTasksLead => 'Tasks for this client';

  @override
  String get sellerClientsSituation => 'Situation details';

  @override
  String get sellerClientsSituationHint =>
      'What happened, when, and what the client needs';

  @override
  String get sellerClientsDocsAdd => 'Attach a document';

  @override
  String get sellerClientsDocsAddMore => 'Attach another document';

  @override
  String get sellerClientsDocsNote =>
      'Optional. A scan, photo or file is saved to the client\'s folder.';

  @override
  String get sellerClientsDocsSheet => 'Where is the document?';

  @override
  String sellerClientsDocsLimit(int n) {
    return 'You can attach up to $n documents.';
  }

  @override
  String sellerClientsDocName(int n) {
    return 'Document $n';
  }

  @override
  String get sellerClientsDocRemove => 'Remove';

  @override
  String sellerClientsDocsUploading(int done, int total) {
    return 'Uploading documents · $done/$total';
  }

  @override
  String sellerClientsDocsFailedTitle(int n) {
    return 'Client saved, $n document(s) not uploaded';
  }

  @override
  String get sellerClientsDocsFailedLead =>
      'The documents are waiting in My files. Open the client\'s folder and tap Upload here.';

  @override
  String get sellerClientsDocsOpenFiles => 'Open My files';

  @override
  String get sellerClientsDocsLater => 'Later';

  @override
  String get sellerClientsTileChat => 'Chat';

  @override
  String get sellerClientsRecordings => 'Call recordings';

  @override
  String get sellerClientsRecTranscriptReady => 'Transcript ready';

  @override
  String get sellerClientsRecTranscriptWait => 'Transcript in progress';

  @override
  String get sellerClientsRecTranscriptFailed => 'Transcript failed';

  @override
  String get sellerHomeCalls => 'My calls';

  @override
  String sellerHomeCalendarEvents(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n events',
      one: '$n event',
    );
    return '$_temp0';
  }

  @override
  String get sellerHomeSections => 'Sections';

  @override
  String get sellerHomeInProgress => 'Cases in progress';

  @override
  String get sellerHomeSeeAll => 'See all';

  @override
  String get sellerHomeActiveOrders => 'Active orders';

  @override
  String get sellerHomeMyProfile => 'My profile';

  @override
  String get sellerHomeEmptyTitle => 'No cases in progress yet';

  @override
  String get sellerHomeEmptyText =>
      'When a client places an order, it shows up here. Check that clients can see your services.';

  @override
  String get sellerHomeEmptyWaitingText =>
      'Orders you accept will show up here.';

  @override
  String get sellerHomeEmptyCta => 'Open my services';

  @override
  String get sellerHomeVerifyTitle => 'Get verified';

  @override
  String sellerHomeVerifyLead(int done, int total) {
    return '$done of $total steps done. Once you\'re verified, clients can order from you.';
  }

  @override
  String get sellerHomeVerifyLeadPlain =>
      'Complete your profile. Once you\'re verified, clients can order from you.';

  @override
  String get sellerHomeVerifyReadyLead =>
      'All steps are done. Submit for review. Once you\'re verified, clients can order from you.';

  @override
  String get sellerHomeVerifySubmittedTitle => 'Your account is under review';

  @override
  String get sellerHomeVerifySubmittedLead =>
      'Your application was sent and will be reviewed within 24 hours. Orders open once you\'re verified.';

  @override
  String get sellerHomeVerifyChangesTitle => 'Changes needed';

  @override
  String get sellerHomeVerifyChangesLead =>
      'The reviewer asked you to fix some details. Fix them and submit again.';

  @override
  String get sellerHomeStepPricingLawyer => 'Service prices';

  @override
  String get sellerHomeStepProfileText =>
      'Add your name, region and a few words about you';

  @override
  String get sellerHomeStepIdentityText => 'Done on the website';

  @override
  String get sellerHomeStepDocumentsAdvocate =>
      'Upload your advocate\'s certificate';

  @override
  String get sellerHomeStepDocumentsLawyer => 'Upload your diploma';

  @override
  String get sellerHomeStepServicesText => 'Choose the services you offer';

  @override
  String get sellerHomeStepPricingText =>
      'Set the price of a 1-hour consultation';

  @override
  String get sellerHomeStepPricingLawyerText =>
      'Set the prices of your services';

  @override
  String sellerHomeTrialDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'TH AI free period: $n days left',
      one: 'TH AI free period: $n day left',
    );
    return '$_temp0';
  }

  @override
  String get sellerHomeTrialToday => 'TH AI free period ends today';

  @override
  String get sellerHomeTrialEndedTitle => 'TH AI free period has ended';

  @override
  String get sellerHomeTrialEndedText =>
      'AI helpers work with an active paid subscription.';

  @override
  String get sellerHomeTrialEndedAction => 'Choose a plan';

  @override
  String get sellerHomeCalendarMonth => 'Show the whole month';

  @override
  String get sellerHomeCalendarWeek => 'Show this week only';

  @override
  String get sellerKitMenuUrgent => 'Urgent requests';

  @override
  String get sellerKitMenuDocuments => 'Document requests';

  @override
  String get sellerKitMenuVerify => 'Get verified';

  @override
  String get sellerKitSourceAssignment => 'Sent to you';

  @override
  String get sellerKitSourceOffer => 'Offer';

  @override
  String get sellerKitSourceDocument => 'Document request';

  @override
  String get sellerKitPaid => 'Paid';

  @override
  String get sellerKitAnswerNow => 'Please reply';

  @override
  String get sellerKitAnswerOverText => 'An operator now handles the order';

  @override
  String get sellerKitReadOnlyTitle => 'Taking orders is off';

  @override
  String get sellerKitReadOnlyText =>
      'You can\'t reply. When time runs out, the order goes to an operator';

  @override
  String get sellerKitDeclineTitle => 'Why are you declining?';

  @override
  String get sellerKitDeclineNoteNeeded => 'Add a note for the “Other” reason';

  @override
  String get sellerKitDocHint => 'The first lawyer to take it does the work';

  @override
  String get sellerKitLiveTitle => 'Meeting in progress';

  @override
  String get sellerKitLiveLead => 'The client is waiting in the room';

  @override
  String get sellerMeritsAchTitle => 'Professional achievements';

  @override
  String get sellerMeritsAchFilterLabel => 'Achievements by status';

  @override
  String get sellerMeritsAchLiveAi =>
      'The software has checked your achievement documents.';

  @override
  String get sellerMeritsAchLiveReviewed =>
      'A decision was made on your achievement.';

  @override
  String get sellerMeritsAchLiveChat =>
      'The reviewer opened a chat about your achievement.';

  @override
  String get sellerMeritsPublicText => 'What clients see';

  @override
  String get sellerMeritsYourText => 'Your description';

  @override
  String get sellerMeritsFilesTitle => 'Uploaded documents';

  @override
  String sellerMeritsSentOn(String date) {
    return 'Sent: $date';
  }

  @override
  String sellerMeritsDecidedOn(String date) {
    return 'Decision: $date';
  }

  @override
  String get sellerMeritsAchFormLead =>
      'Add a result you achieved during an investigation or in court.';

  @override
  String get sellerMeritsAchEditLead =>
      'The new version goes to review. The previous one stays visible until a decision.';

  @override
  String get sellerMeritsAchPromise =>
      'An approved achievement shows on your profile without personal data and raises your rating.';

  @override
  String get sellerMeritsAchCheck =>
      'Software checks the document first, then a Tezkor Himoya operator decides.';

  @override
  String get sellerMeritsAchWhereWhen => 'Area and date';

  @override
  String get sellerMeritsAchStory => 'About the result';

  @override
  String get sellerMeritsDescLabel => 'Description';

  @override
  String sellerMeritsDescLeft(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'At least $n more characters',
      one: 'At least 1 more character',
    );
    return '$_temp0';
  }

  @override
  String sellerMeritsDescCount(int n, int max) {
    return '$n / $max';
  }

  @override
  String get sellerMeritsCategoryLoading => 'Loading the list';

  @override
  String get sellerMeritsCategoryFailed => 'Couldn\'t load the list.';

  @override
  String get sellerMeritsAddFile => 'Add a file';

  @override
  String sellerMeritsFilesRange(int min, int max) {
    return '$min–$max files';
  }

  @override
  String sellerMeritsFileUploading(int percent) {
    return 'Uploading · $percent%';
  }

  @override
  String get sellerMeritsFileDone => 'Uploaded';

  @override
  String get sellerMeritsRemoveFile => 'Remove the file';

  @override
  String get sellerMeritsSectionDone => 'This part is done';

  @override
  String get sellerMeritsExpTitle => 'Work experience';

  @override
  String get sellerMeritsExpLead =>
      'Add each workplace separately. Tezkor Himoya checks every record.';

  @override
  String get sellerMeritsExpFilterLabel => 'Experience by type';

  @override
  String get sellerMeritsExpCategorySection => 'Advocacy practice';

  @override
  String get sellerMeritsExpCategoryNote =>
      'Experience by service area. Once approved, it counts for your price and rating.';

  @override
  String get sellerMeritsExpPreSection => 'Work before advocacy';

  @override
  String get sellerMeritsExpPreNote =>
      'Jobs at public bodies or companies. They don\'t count as advocacy experience.';

  @override
  String get sellerMeritsExpLiveReviewed =>
      'A decision was made on your experience.';

  @override
  String get sellerMeritsExpLiveChat =>
      'The reviewer opened a chat about your experience.';

  @override
  String sellerMeritsRevisions(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n revisions',
      one: '1 revision',
    );
    return '$_temp0';
  }

  @override
  String get sellerMeritsExpPendingKeeps =>
      'Until the edit is reviewed, the previous approved version stays in force.';

  @override
  String get sellerMeritsKindTitle => 'Which experience are you adding?';

  @override
  String get sellerMeritsKindLead => 'Tezkor Himoya checks both kinds.';

  @override
  String get sellerMeritsKindCategoryText =>
      'Your workplace and positions as an advocate.';

  @override
  String get sellerMeritsKindPreText =>
      'The organization and positions before advocacy.';

  @override
  String get sellerMeritsPreFormLead =>
      'Tezkor Himoya checks the record. Documents stay private.';

  @override
  String get sellerMeritsExpArea => 'Area';

  @override
  String sellerMeritsSubsN(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n subcategories',
      one: '1 subcategory',
    );
    return '$_temp0';
  }

  @override
  String get sellerMeritsExpWork => 'Workplace and positions';

  @override
  String get sellerMeritsPreWork => 'Organization and positions';

  @override
  String get sellerMeritsPeriodNow => 'Working here now';

  @override
  String get sellerMeritsPeriodEnded => 'Finished';

  @override
  String get sellerMeritsPeriodLabel => 'Work status';

  @override
  String get sellerMeritsDutiesOptional => 'Duties (optional)';

  @override
  String sellerMeritsRemovePosition(int n) {
    return 'Remove position $n';
  }

  @override
  String get sellerMeritsDurLess => 'Under a month';

  @override
  String get sellerMeritsParallelNote =>
      'If you worked somewhere else at the same time, add it as a separate record. Overlapping periods are not counted twice.';

  @override
  String get sellerMeritsPreParallelNote =>
      'Add a separate record for each organization. The system merges overlapping periods itself.';

  @override
  String get sellerMeritsExpStory => 'What you did';

  @override
  String get sellerMeritsExpStoryHint => 'Briefly describe what you did there.';

  @override
  String get sellerMeritsPreStoryHint =>
      'Briefly describe your work at this organization.';

  @override
  String get sellerMeritsExpFilesHint =>
      'Optional. Upload an employment record, an order or a certificate if you have one.';

  @override
  String get sellerMeritsWhyCheck =>
      'Tezkor Himoya compares the document with the workplace and dates.';

  @override
  String get sellerMeritsWhyPrivate =>
      'Only you and the reviewer see the files.';

  @override
  String get sellerMeritsWhyGain =>
      'Approved experience raises trust in your profile and your price ceiling.';

  @override
  String get sellerMeritsEmptyHint => 'Tap the button below to add one.';

  @override
  String get sellerMeritsExpWorkHint =>
      'Enter the organization and each position there with its dates.';

  @override
  String get sellerMeritsPreWorkHint =>
      'If you held several positions there, add them all.';

  @override
  String get sellerMeritsExpDescHint =>
      'For example: since 2018 I have represented clients in family disputes in court.';

  @override
  String get sellerMeritsAchDescHint =>
      'For example: on appeal the charge was softened and the sentence became suspended.';

  @override
  String get sellerMeritsPreDescHint =>
      'For example: at the prosecutor\'s office I handled oversight of civil cases.';

  @override
  String get sellerMoneyBalance => 'Tezkor Himoya balance';

  @override
  String get sellerMoneyPending => 'Pending';

  @override
  String sellerMoneyMonthPill(String amount) {
    return 'This month: $amount';
  }

  @override
  String get sellerMoneyFirstPayout => 'Shows here after your first paid order';

  @override
  String get sellerMoneyNoData => 'No data yet';

  @override
  String get sellerMoneyOpenHint => 'Open payments';

  @override
  String get sellerMoneyTitle => 'Payments';

  @override
  String get sellerMoneyIncome => 'Income';

  @override
  String get sellerMoneyToday => 'Income today';

  @override
  String get sellerMoneyMonth => 'Income this month';

  @override
  String get sellerMoneyViaLexgo => 'Income via Tezkor Himoya';

  @override
  String get sellerMoneyPeriodAllTime => 'All time';

  @override
  String get sellerMoneyPeriodMonth => 'This month';

  @override
  String get sellerMoneyPeriodToday => 'Today';

  @override
  String get sellerMoneyStages =>
      'Tezkor Himoya pays out each order in stages.';

  @override
  String get sellerMoneyRecent => 'Recent orders';

  @override
  String get sellerMoneyRecentLead => 'Amount is the full order price.';

  @override
  String get sellerMoneyClientPaid => 'Client paid';

  @override
  String get sellerMoneyClientWaiting => 'Awaiting client payment';

  @override
  String get sellerMoneyRecentEmptyTitle => 'No orders yet';

  @override
  String get sellerMoneyRecentEmptyText =>
      'When a client places an order, its amount shows here.';

  @override
  String get sellerMoneyLocked =>
      'Payments open once your account is verified.';

  @override
  String sellerMoneyMore(int count) {
    return '$count more';
  }

  @override
  String get sellerMoneyLess => 'Collapse';

  @override
  String get sellerMoneyNoDate => 'No date';

  @override
  String get sellerMoneyToastPayoutTitle => 'Payout sent';

  @override
  String get sellerMoneyToastPayoutText =>
      'The payment for the finished work has been sent to your account.';

  @override
  String get sellerMoneyToastPaidTitle => 'Order paid';

  @override
  String get sellerMoneyToastPaidText =>
      'The client\'s payment is confirmed. Open the order to see the next step.';

  @override
  String get sellerMoneyToastOfferTitle => 'New price offer';

  @override
  String get sellerMoneyToastOfferText =>
      'The client proposed a different price for the order. Reply before the offer expires.';

  @override
  String get sellerMoneyToastReworkTitle => 'Work reopened';

  @override
  String get sellerMoneyToastReworkText =>
      'The complaint was found valid. The order moved from “Completed” back to “In progress”. Please redo the work.';

  @override
  String get sellerMoneyToastComplaintRefundTitle => 'A refund was decided';

  @override
  String get sellerMoneyToastComplaintRefundText =>
      'The call center decided to refund the client.';

  @override
  String get sellerMoneyToastComplaintClosedTitle => 'Complaint closed';

  @override
  String get sellerMoneyToastComplaintClosedText =>
      'The complaint was found invalid. The payout is ready for release.';

  @override
  String get sellerMoneyToastComplaintOtherTitle => 'The complaint was decided';

  @override
  String get sellerMoneyToastComplaintOtherText =>
      'See the decision on the order page.';

  @override
  String get sellerMoneyToastReviewCreatedTitle =>
      'Cancellation request under review';

  @override
  String get sellerMoneyToastReviewCreatedText =>
      'An operator will review it; the deadline is paused.';

  @override
  String get sellerMoneyToastReviewResolvedTitle =>
      'Cancellation request resolved';

  @override
  String get sellerMoneyToastReviewContinue => 'The work continues.';

  @override
  String get sellerMoneyToastReviewNewPrice =>
      'A new price was set for the order.';

  @override
  String get sellerMoneyToastReviewCancel => 'The order was cancelled.';

  @override
  String get sellerMoneyToastReviewReassign =>
      'The order was reassigned to another provider.';

  @override
  String get sellerMoneyToastReviewRefund =>
      'A refund to the client has been started.';

  @override
  String get sellerMoneyToastReviewOther =>
      'See the order for the details of the decision.';

  @override
  String get sellerMoneyToastReviewChat =>
      'A separate chat with the operator is open for the discussion.';

  @override
  String get sellerMoneyToastChatOpenedTitle => 'Discussion opened';

  @override
  String get sellerMoneyToastChatOpenedText =>
      'The call center opened a separate cancellation discussion.';

  @override
  String get sellerMoneyToastChatClosedTitle => 'Discussion closed';

  @override
  String get sellerMoneyToastChatClosedText => 'Its history stays readable.';

  @override
  String get sellerMoneyToastReassignTitle => 'Order reassigned';

  @override
  String get sellerMoneyToastReassignText =>
      'An operator reassigned the order. See its status on the order page.';

  @override
  String get sellerMoneyToastExtraApprovedTitle =>
      'Supplemental payment confirmed';

  @override
  String get sellerMoneyToastExtraApprovedText =>
      'Work continues at the new price.';

  @override
  String get sellerMoneyToastExtraRejectedTitle =>
      'Supplemental payment rejected';

  @override
  String get sellerMoneyToastExtraRejectedText =>
      'Work continues on the original terms.';

  @override
  String get sellerMoneyToastExtraEscalatedTitle =>
      'Supplemental payment with an operator';

  @override
  String get sellerMoneyToastExtraEscalatedText =>
      'It wasn\'t confirmed within 24 hours. An operator will now review it.';

  @override
  String get sellerMoneyToastExtraExpiredTitle =>
      'Supplemental payment expired';

  @override
  String get sellerMoneyToastExtraExpiredText =>
      'The request wasn\'t confirmed within 24 hours.';

  @override
  String get sellerMoneyToastExtraWarningTitle =>
      'Supplemental payment is about to expire';

  @override
  String get sellerMoneyToastExtraWarningText =>
      'The request will soon pass to an operator.';

  @override
  String get sellerMoneyToastRefundApprovedTitle =>
      'Refund to the client approved';

  @override
  String get sellerMoneyToastRefundApprovedText =>
      'See the payment status on the order page.';

  @override
  String get sellerMoneyToastRefundRejectedTitle => 'Refund rejected';

  @override
  String get sellerMoneyToastRefundRejectedText =>
      'The details are on the order page.';

  @override
  String get sellerMoneyToastRefundProcessingTitle =>
      'Refund to the client in progress';

  @override
  String get sellerMoneyToastRefundProcessingText =>
      'An operator is processing the refund; the order page shows its status.';

  @override
  String sellerMoneyCompactMln(String n) {
    return '${n}M';
  }

  @override
  String sellerMoneyCompactK(String n) {
    return '${n}K';
  }

  @override
  String sellerMoneyMonthShort(String amount) {
    return 'This month +$amount';
  }

  @override
  String get sellerMoneyHide => 'Hide amount';

  @override
  String get sellerMoneyShow => 'Show amount';

  @override
  String get sellerMoneyHidden => 'Amount hidden';

  @override
  String get sellerMoneyPayoutState => 'Payout status';

  @override
  String get sellerMoneyReleased => 'Sent for payout';

  @override
  String get sellerMoneyHeld => 'On hold';

  @override
  String get sellerMoneyAuthor => 'Author share';

  @override
  String sellerMoneyAuthorPending(String amount) {
    return '$amount more pending';
  }

  @override
  String get sellerOrderPageNow => 'Current stage';

  @override
  String sellerOrderPageDue(String date) {
    return 'Due: $date';
  }

  @override
  String get sellerOrderPageWorkDone => 'Work done';

  @override
  String get sellerOrderPageDelivered => 'Result delivered';

  @override
  String sellerOrderPageStepA11y(String step, String state) {
    return '$step. $state';
  }

  @override
  String get sellerOrderPageStepDone => 'Done';

  @override
  String get sellerOrderPageStepNext => 'Still ahead';

  @override
  String get sellerOrderPageClientOpen => 'Open client card';

  @override
  String get sellerOrderPageActChat => 'Chat';

  @override
  String get sellerOrderPageActCall => 'Call';

  @override
  String get sellerOrderPageActDocument => 'Request document';

  @override
  String get sellerOrderPageActTask => 'Add task';

  @override
  String get sellerOrderPageActSupplemental => 'Extra payment';

  @override
  String get sellerOrdersCase => 'CASE';

  @override
  String get sellerOrdersStepAccept => 'Accept';

  @override
  String get sellerOrdersStepStart => 'Start';

  @override
  String get sellerOrdersStepWork => 'Work';

  @override
  String get sellerOrdersStepDeliver => 'Deliver';

  @override
  String sellerOrdersStepOf(int step, String label) {
    return '$step/4 · $label';
  }

  @override
  String get sellerOrdersNewEmptyTitle => 'No new orders';

  @override
  String get sellerOrdersNewEmptyText =>
      'When a client places an order, it shows up here. Make sure clients can see your services.';

  @override
  String get sellerOrdersNewEmptyCta => 'Open my services';

  @override
  String get sellerOrdersActiveEmpty => 'No active orders right now';

  @override
  String get sellerOrdersDoneEmpty => 'No finished orders yet';

  @override
  String get sellerOrdersPayWaitTitle => 'Waiting for the client\'s payment';

  @override
  String get sellerOrdersPayWaitText =>
      'You\'ll start once the payment is confirmed';

  @override
  String get sellerOrdersNegTurnTitle => 'Reply to the price offer';

  @override
  String get sellerOrdersNegWaitTitle => 'Waiting for the client\'s reply';

  @override
  String get sellerOrdersStartTitle => 'Start the work';

  @override
  String get sellerOrdersStartText =>
      'The delivery deadline counts from the start';

  @override
  String get sellerOrdersPausedTitle => 'Work is paused';

  @override
  String get sellerOrdersPausedText =>
      'The client is reviewing the extra payment';

  @override
  String get sellerOrdersDeliveredTitle => 'Result delivered';

  @override
  String sellerOrdersCreatedAt(String date) {
    return 'Ordered: $date';
  }

  @override
  String get sellerOrdersRowDetails => 'Order details';

  @override
  String get sellerOrdersRowQuestion => 'Client\'s question';

  @override
  String get sellerOrdersRowPayment => 'Payment';

  @override
  String get sellerOrdersRowHistory => 'Order history';

  @override
  String get sellerOrdersPayAmount => 'Amount';

  @override
  String get sellerOrdersPayStatus => 'Status';

  @override
  String get sellerOrdersDeliverAction => 'Deliver the result';

  @override
  String get sellerOrdersHistoryCreated => 'Order placed';

  @override
  String get sellerOrdersHistoryStarted => 'Work started';

  @override
  String get sellerOrdersHistoryLater =>
      'Completes once you deliver the result';

  @override
  String get sellerOrdersDeclinedTitle => 'You declined this order';

  @override
  String get sellerOrdersDeclinedText =>
      'The order will go to another specialist.';

  @override
  String get sellerOrdersChatReadOnly =>
      'The order is closed. The chat is read-only';

  @override
  String get sellerOrdersBudget => 'Client\'s budget';

  @override
  String get sellerOrdersReason => 'Reason';

  @override
  String get sellerOrdersNote => 'Note';

  @override
  String get sellerOrdersOptional => 'Optional';

  @override
  String get sellerOrdersAnswerAssignHint =>
      'If time runs out, the order goes to another specialist';

  @override
  String get sellerOrdersAnswerOfferHint =>
      'Another specialist can take it too';

  @override
  String get sellerOrdersReassignedHint =>
      'Handed over from another specialist. The earlier chat isn\'t visible; accept and a new chat opens';

  @override
  String sellerOrdersBusinessDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n working days',
      one: '$n working day',
    );
    return '$_temp0';
  }

  @override
  String get sellerOrdersWeekendNote => 'Saturdays and Sundays don\'t count';

  @override
  String sellerOrdersPausedLeft(String time) {
    return 'Time left: $time. Time doesn\'t run while the cancellation request is under review.';
  }

  @override
  String get sellerOrdersOverdueTitle => 'Overdue';

  @override
  String sellerOrdersOverdueDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n days late',
      one: '$n day late',
    );
    return '$_temp0';
  }

  @override
  String sellerOrdersOverdueHours(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n hours late',
      one: '$n hour late',
    );
    return '$_temp0';
  }

  @override
  String get sellerOrdersReworkTitle => 'Work reopened';

  @override
  String sellerOrdersReworkTitleN(int n) {
    return 'Work reopened · round $n';
  }

  @override
  String sellerOrdersReworkDue(String date) {
    return 'Rework due: $date';
  }

  @override
  String get sellerOrdersReworkOver => 'The rework deadline has passed';

  @override
  String get sellerOrdersReworkText =>
      'The client\'s complaint was found valid. The order moved from “Completed” back to “In progress”. Fix the issues and submit the result again.';

  @override
  String get sellerOrdersReworkNote => 'Call center note';

  @override
  String sellerOrdersReworkDecided(String date) {
    return 'Decided: $date';
  }

  @override
  String get sellerOrdersReworkPayoutHeld =>
      'The final payout is held until the work is resubmitted';

  @override
  String get sellerOrdersRatingWindowText =>
      'Time left for the client to rate. The final payout is released once the window closes.';

  @override
  String get sellerOrdersSlaTitle => 'Contact the client';

  @override
  String sellerOrdersSlaLeftClock(String time) {
    return '$time left';
  }

  @override
  String sellerOrdersSlaLeftHours(int h, int m) {
    return '$h h $m min left';
  }

  @override
  String get sellerOrdersSlaLate => 'The contact time has passed';

  @override
  String get sellerOrdersSlaHint =>
      'Contact is the first message, file or call in the order chat';

  @override
  String sellerOrdersSlaDone(String time, String channel) {
    return 'You made contact: $time · $channel';
  }

  @override
  String sellerOrdersSlaDoneAt(String time) {
    return 'You made contact: $time';
  }

  @override
  String get sellerOrdersSlaChannelChat => 'Chat';

  @override
  String get sellerOrdersSlaChannelFile => 'File in chat';

  @override
  String get sellerOrdersSlaChannelAudio => 'Audio call';

  @override
  String get sellerOrdersSlaChannelVideo => 'Video call';

  @override
  String get sellerOrdersCallAudio => 'Audio';

  @override
  String get sellerOrdersCallVideo => 'Video';

  @override
  String get sellerOrdersCallAudioHint => 'Audio call to the client';

  @override
  String get sellerOrdersCallVideoHint => 'Video call to the client';

  @override
  String get sellerOrdersCallAfterPayment =>
      'Audio and video calls open once the payment is confirmed';

  @override
  String get sellerOrdersCallFailed =>
      'Couldn\'t start the call. Please try again.';

  @override
  String get sellerOrdersCallRefused =>
      'Calls aren\'t available for this order. Write in the chat.';

  @override
  String get sellerOrdersCallEndTitle => 'The current call will end';

  @override
  String get sellerOrdersCallEndText =>
      'Another call is in progress. Starting a new one ends it.';

  @override
  String get sellerOrdersCallEndConfirm => 'New call';

  @override
  String get sellerOrdersReassignTitle => 'Reassignment history';

  @override
  String sellerOrdersReassignCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n times',
      one: 'once',
    );
    return '$_temp0';
  }

  @override
  String sellerOrdersReassignBy(String who) {
    return 'Specialist changed by $who';
  }

  @override
  String get sellerOrdersReassignCallCenter => 'the call center';

  @override
  String sellerOrdersReassignReason(String text) {
    return 'Reason: $text';
  }

  @override
  String sellerOrdersReassignFrom(String name) {
    return 'Previous: $name';
  }

  @override
  String sellerOrdersReassignTo(String name) {
    return 'New: $name';
  }

  @override
  String sellerOrdersReassignAcceptedAt(String date) {
    return 'Accepted $date';
  }

  @override
  String sellerOrdersReassignDeadline(String date) {
    return 'Answer by $date';
  }

  @override
  String get sellerOrdersReassignAccepted => 'Accepted';

  @override
  String get sellerOrdersReassignWaiting => 'Waiting for an answer';

  @override
  String get sellerOrdersReassignDeclined => 'Declined';

  @override
  String get sellerOrdersReassignExpired => 'Expired';

  @override
  String get sellerOrdersReassignCancelled => 'Cancelled';

  @override
  String get sellerOrdersReassignOther => 'Status updated';

  @override
  String get sellerOrdersRulesTitle => 'Executor rules';

  @override
  String get sellerOrdersRulesLead =>
      'You perform the service under these rules.';

  @override
  String sellerOrdersRulesCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n rules',
      one: '$n rule',
    );
    return '$_temp0';
  }

  @override
  String get sellerOrdersRuleUntitled => 'Rule';

  @override
  String sellerOrdersRuleAcceptedAt(String date) {
    return 'Accepted $date';
  }

  @override
  String sellerOrdersRulesMore(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Show $n more rules',
      one: 'Show $n more rule',
    );
    return '$_temp0';
  }

  @override
  String get sellerOrdersRulesLess => 'Show less';

  @override
  String get sellerOrdersDocTitle => 'Order document';

  @override
  String get sellerOrdersDocRequired => 'Required';

  @override
  String get sellerOrdersDocOptional => 'Optional';

  @override
  String get sellerOrdersDocLeadCatalog =>
      'The document is prepared from a Tezkor Himoya template. The finished document will be in the chat or the result.';

  @override
  String get sellerOrdersDocLeadEditor =>
      'The document is prepared in the editor as Word (DOCX).';

  @override
  String get sellerOrdersDocLeadChat =>
      'The document file is exchanged in the order chat.';

  @override
  String get sellerOrdersDocOpen => 'Open the document';

  @override
  String get sellerOrdersDocWeb => 'The document is prepared on the website';

  @override
  String get sellerOrdersMissingNegotiation =>
      'The full order opens after payment, but you can answer the price offer now.';

  @override
  String sellerOrdersStartPreview(String date) {
    return 'Start now and it\'s due by $date';
  }

  @override
  String sellerOrdersSeesClientTitle(String title) {
    return 'Client sees: “$title”';
  }

  @override
  String get sellerOrdersSeesYes => 'Client sees this';

  @override
  String get sellerOrdersSeesNo => 'Only you see this';

  @override
  String get sellerOrdersCommChat => 'Chat';

  @override
  String get sellerPackagesTitle => 'Service packages';

  @override
  String get sellerPackagesLead =>
      'Tezkor Himoya sets each package\'s price and contents. You choose which tier you deliver.';

  @override
  String get sellerPackagesStateActive => 'Active';

  @override
  String get sellerPackagesStatePaused => 'Paused';

  @override
  String get sellerPackagesStateAvailable => 'Not on';

  @override
  String get sellerPackagesStateBlocked => 'Not eligible';

  @override
  String get sellerPackagesTierBasic => 'Basic';

  @override
  String get sellerPackagesTierStandard => 'Standard';

  @override
  String get sellerPackagesTierPremium => 'Tezkor Himoya Specialist';

  @override
  String get sellerPackagesExtendedOk => 'You\'ve passed the extended check';

  @override
  String get sellerPackagesExtendedNeeded =>
      'This tier needs the extended check';

  @override
  String get sellerPackagesNotEligible => 'This tier can\'t be turned on yet';

  @override
  String sellerPackagesMissingServices(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count services in the package aren\'t on for you. Turn them on first.',
      one: '$count service in the package isn\'t on for you. Turn it on first.',
    );
    return '$_temp0';
  }

  @override
  String get sellerPackagesReasonExtended =>
      'You need to pass the Tezkor Himoya extended check';

  @override
  String get sellerPackagesReasonBase => 'Your profile isn\'t verified yet';

  @override
  String get sellerPackagesReasonServices =>
      'The package\'s services aren\'t on for you';

  @override
  String get sellerPackagesReasonTier => 'Your level doesn\'t fit this tier';

  @override
  String get sellerPackagesReasonProfile =>
      'Your seller profile isn\'t complete';

  @override
  String get sellerPackagesEnable => 'Turn on';

  @override
  String get sellerPackagesDisable => 'Pause';

  @override
  String get sellerPackagesActivate => 'Turn back on';

  @override
  String get sellerPackagesToastEnable =>
      'Package on. Clients can now choose you';

  @override
  String get sellerPackagesToastActive => 'Package turned back on';

  @override
  String get sellerPackagesToastDisabled =>
      'Package paused. No new orders will come';

  @override
  String get sellerPackagesTierTitle => 'The tier\'s conditions aren\'t met';

  @override
  String get sellerPackagesTierToast =>
      'Couldn\'t turn the tier on. The reasons are on its card.';

  @override
  String get sellerPackagesTierRuleUntitled => 'Tier condition';

  @override
  String get sellerPackagesTierNoReason => 'This condition isn\'t met.';

  @override
  String get sellerPackagesTierHint =>
      'All conditions must be met at once. Update your profile and try again.';

  @override
  String get sellerPackagesActionFailed =>
      'That didn\'t work. Please try again.';

  @override
  String get sellerPackagesLocked =>
      'Only verified advocates and lawyers can turn packages on.';

  @override
  String get sellerPackagesLoadFailed => 'Packages didn\'t load.';

  @override
  String get sellerPackagesIncluded => 'Includes';

  @override
  String sellerPackagesSummary(int active, int total) {
    return '$active of $total tiers on';
  }

  @override
  String get sellerPackagesNoneActive => 'No tier is on';

  @override
  String get sellerPackagesContents => 'What\'s included';

  @override
  String get sellerPackagesWhy => 'Why?';

  @override
  String get sellerPackagesLockedShort => 'Can\'t be turned on yet';

  @override
  String get sellerProfileV3PublicView => 'How clients see you';

  @override
  String sellerProfileV3VerifyProgress(int done, int total) {
    return '$done of $total steps done';
  }

  @override
  String get sellerProfileV3VerifyRequestText =>
      'Tezkor Himoya checks your profile and adds the verified badge';

  @override
  String get sellerProfileV3VerifyAskTitle => 'Request verification?';

  @override
  String get sellerProfileV3VerifyAskConfirm => 'Send request';

  @override
  String get sellerProfileV3ScheduleOff => 'No working days set';

  @override
  String get sellerProfileV3EditMain => 'Basics';

  @override
  String get sellerProfileV3FieldName => 'Full name';

  @override
  String get sellerProfileV3FieldEducation => 'Education';

  @override
  String get sellerProfileV3NameRequired => 'Enter your full name';

  @override
  String get sellerProfileV3AdvocacyFromLicense => 'Counted from your licence';

  @override
  String get sellerProfileV3StructureKind => 'Type';

  @override
  String get sellerProfileV3EditBio => 'About me';

  @override
  String get sellerProfileV3BioNoContacts =>
      'No phone numbers, links or addresses.';

  @override
  String get sellerProfileV3EditCases => 'Number of cases';

  @override
  String get sellerProfileV3CasesTotal => 'Total cases';

  @override
  String get sellerProfileV3CasesWon => 'Fully won';

  @override
  String get sellerProfileV3CasesPartial => 'Partly won';

  @override
  String get sellerProfileV3CasesHint => 'Clients see this on your profile.';

  @override
  String get sellerProfileV3AreasEmpty =>
      'No areas yet. Clients look for a specialist by area.';

  @override
  String get sellerProfileV3AreasPick => 'Choose';

  @override
  String get sellerProfileV3AreasAll => 'Select all';

  @override
  String get sellerProfileV3RegionField => 'Region';

  @override
  String get sellerProfileV3AccountSaveFailed =>
      'Your professional details were saved, but the name, email or photo wasn\'t. Please try again.';

  @override
  String get sellerProfileV3AvailDefault =>
      'This is the default schedule. Save your own and clients and reply deadlines will follow it.';

  @override
  String get sellerProfileV3DeadlinesHint =>
      'Deadlines count only during your working hours.';

  @override
  String get sellerProfileV3TimeStart => 'Start time';

  @override
  String get sellerProfileV3TimeEnd => 'End time';

  @override
  String get sellerProfileV3TimeOrder => 'The end must be after the start';

  @override
  String get sellerProfileV3DlManualText => 'A client chose you';

  @override
  String get sellerProfileV3DlSosText => 'Emergency help request';

  @override
  String get sellerProfileV3DeadlineCustom => 'Other value, min';

  @override
  String get sellerProfileV3LicApprovedText =>
      'Your practice period shows on your profile';

  @override
  String get sellerProfileV3ReviewPendingText =>
      'We\'ll let you know once it\'s checked';

  @override
  String get sellerProfileV3LicChangesText =>
      'Read the note and send the licence again';

  @override
  String get sellerProfileV3LicRejectedText =>
      'Read the reason and send a new licence';

  @override
  String get sellerProfileV3LicNotSubmittedText =>
      'Upload your licence. Once it\'s verified, your practice period shows on your profile';

  @override
  String get sellerProfileV3OperatorNote => 'Operator\'s note';

  @override
  String sellerProfileV3YearsMonths(int years, int months) {
    return '$years yr $months mo';
  }

  @override
  String sellerProfileV3Years(int years) {
    return '$years yr';
  }

  @override
  String sellerProfileV3Months(int months) {
    return '$months mo';
  }

  @override
  String sellerProfileV3PeriodsN(int n) {
    return 'Periods: $n';
  }

  @override
  String get sellerProfileV3PickDate => 'Pick a date';

  @override
  String get sellerProfileV3FilterReturned => 'Returned';

  @override
  String get sellerProfileV3AchApprovedText => 'Shown on your profile';

  @override
  String get sellerProfileV3ReviewSteps => 'Review steps';

  @override
  String get sellerProfileV3ChangesText =>
      'Read the note, fix it and send it again';

  @override
  String get sellerProfileV3RejectedText => 'This record wasn\'t accepted';

  @override
  String get sellerProfileV3ExpCancelTitle => 'Cancel the review?';

  @override
  String get sellerProfileV3ExpCancelText =>
      'The edit you sent is removed. Your verified record stays as it is.';

  @override
  String sellerProfileV3VerifyLead(int done, int total) {
    return '$done of $total steps done. Once you\'re verified, clients can order from you.';
  }

  @override
  String get sellerProfileV3VerifyDoneLead =>
      'All steps are done. Send your application for review. Tezkor Himoya checks it within 24 hours.';

  @override
  String get sellerProfileV3VerifySentTitle => 'Sent for review';

  @override
  String get sellerProfileV3VerifySentText =>
      'We\'ll check it within 24 hours and let you know';

  @override
  String get sellerProfileV3StepIdentity => 'Identity check';

  @override
  String get sellerProfileV3StepPricing => 'Consultation fee';

  @override
  String get sellerProfileV3PublicLead =>
      'This is how clients see your profile';

  @override
  String get sellerProfileV3PublicHiddenTitle =>
      'Clients can\'t see your profile yet';

  @override
  String get sellerProfileV3PublicHiddenText =>
      'It appears in the specialists list once you\'re verified. Below is how it will look.';

  @override
  String sellerProfileV3Minutes(int n) {
    return '$n min';
  }

  @override
  String get sellerProfileV3EditPersonal => 'Personal details';

  @override
  String get sellerProfileV3FieldLastName => 'Last name';

  @override
  String get sellerProfileV3FieldFirstName => 'First name';

  @override
  String get sellerProfileV3FieldMiddleName => 'Middle name';

  @override
  String get sellerProfileV3OptionalHint => 'Optional';

  @override
  String get sellerProfileV3LastNameRequired => 'Enter your last name';

  @override
  String get sellerProfileV3FirstNameRequired => 'Enter your first name';

  @override
  String sellerProfileV3NameShown(String name) {
    return 'In your profile: $name';
  }

  @override
  String get sellerProfileV3EmailHint => 'name@mail.uz';

  @override
  String get sellerProfileV3EmailNote => 'Clients don\'t see your email.';

  @override
  String sellerProfileV3Completeness(String percent) {
    return 'Profile $percent complete';
  }

  @override
  String get sellerProfileV3CompletenessDone => 'Your profile is complete';

  @override
  String get sellerProfileV3CompletenessDoneText =>
      'Clients see your full profile.';

  @override
  String get sellerProfileV3CompletenessMissing => 'Missing';

  @override
  String sellerProfileV3CompletenessGo(String item) {
    return '$item: fill in';
  }

  @override
  String get sellerProfileV3ItemPhoto => 'Photo';

  @override
  String get sellerProfileV3ItemEmail => 'Email';

  @override
  String get sellerProfileV3ItemRegion => 'Region';

  @override
  String get sellerProfileV3ItemLanguages => 'Languages';

  @override
  String get sellerProfileV3ItemLicense => 'Licence';

  @override
  String get sellerProfileV3ItemAreas => 'Practice areas';

  @override
  String get sellerProfileV3ItemBio => 'About me';

  @override
  String get sellerProfileV3Preview => 'Preview';

  @override
  String get sellerProfileV3PreviewDraftTitle => 'With unsaved changes';

  @override
  String get sellerProfileV3PreviewDraftText =>
      'Once you save, clients will see your profile like this.';

  @override
  String get sellerProfileV3PreviewBack => 'Back to editing';

  @override
  String get sellerProfileV3StatNew => 'New';

  @override
  String get sellerProfileV3StatReviews => 'Reviews';

  @override
  String get sellerProfileV3StatExperience => 'Work experience';

  @override
  String sellerProfileV3StatYears(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n years',
      one: '$n year',
    );
    return '$_temp0';
  }

  @override
  String get sellerProfileV3ShowcaseTitle => 'How clients see you';

  @override
  String get sellerProfileV3ShowcaseView => 'View';

  @override
  String get sellerProfileV3VerifiedAdvocate =>
      'Advocate verified by Tezkor Himoya';

  @override
  String get sellerProfileV3VerifiedLawyer =>
      'Lawyer verified by Tezkor Himoya';

  @override
  String get sellerProfileV3StatAchievements => 'Approved achievements';

  @override
  String get sellerProfileV3BioLabel => 'A short intro for clients';

  @override
  String sellerProfileV3ShowcaseOrders(int count) {
    return '$count orders completed';
  }

  @override
  String get sellerProfileV3ShowcaseNoOrders => 'No completed orders yet';

  @override
  String sellerProfileV3ShowcaseAchievements(int count) {
    return '$count achievements verified';
  }

  @override
  String get sellerProfileV3PromoTitle => 'Work faster with TH AI';

  @override
  String get sellerProfileV3PromoText =>
      'Document drafts, case analysis and answers in seconds.';

  @override
  String get sellerProfileV3PromoAction => 'Choose';

  @override
  String get sellerProfileV3StructureRequired => 'Choose the structure type';

  @override
  String get sellerProfileV3OrgNameRequired => 'Enter the structure name';

  @override
  String get sellerProfileV3ReqTitle => 'Structure details';

  @override
  String get sellerProfileV3ReqNote =>
      'All fields are required. Enter them as in your structure\'s documents.';

  @override
  String get sellerProfileV3ReqInn => 'Taxpayer ID (STIR)';

  @override
  String get sellerProfileV3ReqAddress => 'Legal address';

  @override
  String get sellerProfileV3ReqAddressHint => 'Region, city, street, building';

  @override
  String get sellerProfileV3ReqDirector => 'Head\'s full name';

  @override
  String get sellerProfileV3ReqDirectorHint =>
      'Last name, first name, patronymic';

  @override
  String get sellerProfileV3ReqPhone => 'Phone';

  @override
  String get sellerProfileV3ReqBank => 'Bank name';

  @override
  String get sellerProfileV3ReqBankHint => 'For example, Kapitalbank';

  @override
  String get sellerProfileV3ReqAccount => 'Account number';

  @override
  String get sellerProfileV3ReqMfo => 'Bank MFO code';

  @override
  String sellerProfileV3ReqDigitsHint(int n) {
    return '$n digits';
  }

  @override
  String get sellerProfileV3ReqMissing => 'This field is required';

  @override
  String sellerProfileV3ReqDigits(int n) {
    return 'Must be $n digits';
  }

  @override
  String get sellerProfileV3ReqPhoneFormat => 'Enter the full phone number';

  @override
  String get sellerProfileV3ReqTooShort => 'Please write it in full';

  @override
  String get sellerProposalsTitle => 'My service proposals';

  @override
  String get sellerProposalsOne => 'Proposal';

  @override
  String get sellerProposalsEdit => 'Edit proposal';

  @override
  String get sellerProposalsNewTitle => 'New service proposal';

  @override
  String get sellerProposalsNewLead =>
      'Describe the service in full. Tezkor Himoya will review it. Once approved, it joins the catalogue.';

  @override
  String get sellerProposalsImproveTitle => 'Improve a service';

  @override
  String get sellerProposalsImproveLead =>
      'Fill in only the parts of the service that change.';

  @override
  String get sellerProposalsKindNew => 'New service';

  @override
  String get sellerProposalsKindImprove => 'Improvement';

  @override
  String get sellerProposalsImprove => 'Suggest an improvement';

  @override
  String get sellerProposalsStatusDraft => 'Draft';

  @override
  String get sellerProposalsStatusSubmitted => 'Under review';

  @override
  String get sellerProposalsStatusChanges => 'Changes requested';

  @override
  String get sellerProposalsStatusRejected => 'Rejected';

  @override
  String get sellerProposalsStatusApproved => 'Approved';

  @override
  String get sellerProposalsStatusWithdrawn => 'Withdrawn';

  @override
  String get sellerProposalsIntroTitle =>
      'Let\'s grow the service catalogue together';

  @override
  String get sellerProposalsIntroText =>
      'Suggest a new service or improve an existing one. To improve a service, open it in My services.';

  @override
  String sellerProposalsOpenCount(int open, int limit) {
    return 'Open proposals: $open / $limit';
  }

  @override
  String get sellerProposalsEmpty =>
      'No proposals yet. Suggest your first service.';

  @override
  String get sellerProposalsCreate => 'Suggest a service';

  @override
  String get sellerProposalsEntryTitle => 'Suggest a service';

  @override
  String get sellerProposalsEntryText =>
      'Add a service the catalogue lacks or improve an existing one';

  @override
  String get sellerProposalsNotEligibleTitle => 'You can\'t send proposals yet';

  @override
  String sellerProposalsWhyExperience(
    String years,
    String minLegal,
    String minAdvokat,
  ) {
    return 'You need at least $minLegal years of verified legal experience or $minAdvokat years as an advocate. Verified now: $years years.';
  }

  @override
  String get sellerProposalsWhyProfile =>
      'Your profile needs to be verified first.';

  @override
  String get sellerProposalsWhyInactive =>
      'Your account isn\'t active. Please contact support.';

  @override
  String get sellerProposalsWhyExternal =>
      'Only advocates and lawyers working on the platform can send proposals.';

  @override
  String get sellerProposalsFixExperience => 'Verify experience';

  @override
  String get sellerProposalsFixLicense => 'Verify licence';

  @override
  String get sellerProposalsFixProfile => 'Get verified';

  @override
  String get sellerProposalsFixSupport => 'Contact support';

  @override
  String get sellerProposalsCardService => 'Service';

  @override
  String get sellerProposalsCardPrice => 'Price and time';

  @override
  String get sellerProposalsCardDocuments => 'Required documents';

  @override
  String get sellerProposalsCardTerms => 'Search words';

  @override
  String get sellerProposalsCardChecklist => 'Checklist';

  @override
  String get sellerProposalsCardPayout => 'Payout plan';

  @override
  String get sellerProposalsCardAi => 'TH AI help';

  @override
  String get sellerProposalsCardWhy => 'Change and reason';

  @override
  String get sellerProposalsCardDescription => 'Service description';

  @override
  String get sellerProposalsCategory => 'Category';

  @override
  String get sellerProposalsCategoryPick => 'Choose a category';

  @override
  String get sellerProposalsName => 'Service name';

  @override
  String get sellerProposalsNameHint =>
      'For example, employment contract review';

  @override
  String get sellerProposalsDescription => 'Description';

  @override
  String get sellerProposalsDescriptionHint =>
      'What the client gets and how the work is done';

  @override
  String get sellerProposalsPrice => 'Price';

  @override
  String get sellerProposalsSom => 'UZS';

  @override
  String get sellerProposalsPriceInvalid => 'Enter a price';

  @override
  String get sellerProposalsDuration => 'Delivery time';

  @override
  String get sellerProposalsDurationInvalid => 'Enter a time';

  @override
  String get sellerProposalsUnit => 'Time unit';

  @override
  String get sellerProposalsUnitMinute => 'minutes';

  @override
  String get sellerProposalsUnitHour => 'hours';

  @override
  String get sellerProposalsUnitDay => 'days';

  @override
  String get sellerProposalsExecutor => 'Who does it';

  @override
  String get sellerProposalsExecAdvokat => 'Advocate only';

  @override
  String get sellerProposalsExecYurist => 'Lawyer';

  @override
  String get sellerProposalsExecEither => 'Advocate or lawyer';

  @override
  String get sellerProposalsDocumentsCaption =>
      'The client prepares them before ordering.';

  @override
  String get sellerProposalsDocument => 'Document';

  @override
  String get sellerProposalsDocumentHint => 'For example, passport copy';

  @override
  String get sellerProposalsTermsCaption =>
      'Clients will also find the service by these words.';

  @override
  String get sellerProposalsTerm => 'Word';

  @override
  String get sellerProposalsTermHint => 'For example, dismissal';

  @override
  String get sellerProposalsAdd => 'Add';

  @override
  String get sellerProposalsRemove => 'Remove';

  @override
  String get sellerProposalsChecklistCaption =>
      'The provider ticks each item once it\'s done. The client follows the work on this list.';

  @override
  String get sellerProposalsChecklistEmpty =>
      'Add at least one checklist item.';

  @override
  String get sellerProposalsRequired => 'Required';

  @override
  String get sellerProposalsOptional => 'Optional';

  @override
  String sellerProposalsClientSees(String title) {
    return 'Client sees: $title';
  }

  @override
  String get sellerProposalsItemAdd => 'Add item';

  @override
  String get sellerProposalsItemNew => 'New item';

  @override
  String get sellerProposalsItemEdit => 'Edit item';

  @override
  String get sellerProposalsItemLead => 'One step the provider completes.';

  @override
  String get sellerProposalsItemRemove => 'Delete item';

  @override
  String get sellerProposalsItemExecutor => 'Name for the provider';

  @override
  String get sellerProposalsItemExecutorHint =>
      'For example, studying the documents';

  @override
  String get sellerProposalsItemClient => 'Name the client sees';

  @override
  String get sellerProposalsItemClientHint =>
      'For example, your documents are being studied';

  @override
  String get sellerProposalsItemRequired => 'Required item';

  @override
  String get sellerProposalsItemProof => 'How it\'s confirmed';

  @override
  String get sellerProposalsItemProofHelper =>
      'A tick is always there. You can also ask for a comment, photo or file.';

  @override
  String get sellerProposalsItemSection => 'Payout stage';

  @override
  String get sellerProposalsItemSectionHelper =>
      'Once the stage\'s items are done, the stage is paid.';

  @override
  String get sellerProposalsMethodCheckbox => 'Tick';

  @override
  String get sellerProposalsMethodComment => 'Comment';

  @override
  String get sellerProposalsMethodImage => 'Photo';

  @override
  String get sellerProposalsMethodFile => 'File';

  @override
  String get sellerProposalsPayoutCaption =>
      '40% is paid when the order is accepted. Split the other 60% into stages.';

  @override
  String get sellerProposalsPayoutAcceptance => 'When the order is accepted';

  @override
  String get sellerProposalsPayoutAcceptanceNote => 'Fixed';

  @override
  String get sellerProposalsReleaseOnComplete => 'When the stage is done';

  @override
  String get sellerProposalsReleaseDelayed =>
      '15 minutes after the service is completed';

  @override
  String get sellerProposalsPayoutOk => '100% in total. The plan is correct.';

  @override
  String sellerProposalsPayoutLeft(int n) {
    return 'Split another $n%.';
  }

  @override
  String sellerProposalsPayoutOver(int n) {
    return 'The stages add up to $n% too much.';
  }

  @override
  String get sellerProposalsPayoutNoDelayed =>
      'At least one stage must be paid after the service is completed.';

  @override
  String sellerProposalsPayoutCommission(int n) {
    return 'Stages paid after completion must add up to at least $n%.';
  }

  @override
  String get sellerProposalsPayoutEmpty =>
      'Every stage needs a name and a percent.';

  @override
  String get sellerProposalsSectionAdd => 'Add stage';

  @override
  String get sellerProposalsSectionNew => 'New stage';

  @override
  String get sellerProposalsSectionEdit => 'Edit stage';

  @override
  String get sellerProposalsSectionLead =>
      'A part of the work. Its share is paid once it\'s done.';

  @override
  String get sellerProposalsSectionRemove => 'Delete stage';

  @override
  String get sellerProposalsSectionTitle => 'Stage name';

  @override
  String get sellerProposalsSectionTitleHint =>
      'For example, the claim is ready';

  @override
  String get sellerProposalsSectionPercent => 'Share';

  @override
  String sellerProposalsSectionFree(int n) {
    return 'Free: $n%';
  }

  @override
  String sellerProposalsSectionPercentRange(int n) {
    return 'Enter a number from 1 to $n';
  }

  @override
  String get sellerProposalsSectionDelayed =>
      'Pay after the service is completed';

  @override
  String sellerProposalsSectionDelayedHelper(int n) {
    return 'The money arrives 15 minutes after the service is completed. Such stages must add up to at least $n%.';
  }

  @override
  String get sellerProposalsSectionFirst => 'Main work';

  @override
  String get sellerProposalsSectionFinal => 'Final result';

  @override
  String get sellerProposalsSectionUntitled => 'Untitled stage';

  @override
  String get sellerProposalsAi => 'How TH AI should help';

  @override
  String get sellerProposalsAiHint =>
      'For example, find risky clauses in the client\'s documents';

  @override
  String get sellerProposalsRationale => 'What changes and why';

  @override
  String get sellerProposalsRationaleHint =>
      'For example, clients often forget this document';

  @override
  String sellerProposalsRationaleShort(int n) {
    return 'Write at least $n characters';
  }

  @override
  String get sellerProposalsChangeDocuments => 'Change the document list';

  @override
  String get sellerProposalsChangeChecklist => 'Change the checklist';

  @override
  String get sellerProposalsNoChanges =>
      'Make at least one change: description, documents or checklist.';

  @override
  String get sellerProposalsFixFields => 'Fill in the marked fields.';

  @override
  String get sellerProposalsSaveDraft => 'Save draft';

  @override
  String get sellerProposalsChangesNote => 'Reviewer\'s note';

  @override
  String get sellerProposalsRejectedNote => 'Reason for rejection';

  @override
  String get sellerProposalsOutdatedTitle => 'The service has been updated';

  @override
  String get sellerProposalsOutdatedText =>
      'The service changed after you wrote your proposal. Update the proposal to match the new version.';

  @override
  String get sellerProposalsRebase => 'Update';

  @override
  String get sellerProposalsRebased =>
      'The proposal now matches the new version';

  @override
  String get sellerProposalsMore => 'Actions';

  @override
  String get sellerProposalsHistory => 'History';

  @override
  String get sellerProposalsEventCreated => 'Created';

  @override
  String get sellerProposalsEventUpdated => 'Updated';

  @override
  String get sellerProposalsEventRebased => 'Updated to the new version';

  @override
  String get sellerProposalsSubmit => 'Send for review';

  @override
  String get sellerProposalsSubmitTitle => 'Send the proposal?';

  @override
  String get sellerProposalsSubmitText =>
      'You can\'t edit the proposal while it\'s under review. The result comes as a notification.';

  @override
  String get sellerProposalsSubmitted => 'The proposal was sent for review';

  @override
  String get sellerProposalsWithdraw => 'Withdraw';

  @override
  String get sellerProposalsWithdrawTitle => 'Withdraw the proposal?';

  @override
  String get sellerProposalsWithdrawText =>
      'The proposal will be closed. You can send a new one later.';

  @override
  String get sellerProposalsWithdrawn => 'The proposal was withdrawn';

  @override
  String get sellerProposalsErrLimit =>
      'You can have up to 10 open proposals at once. Wait for a decision on one or withdraw it.';

  @override
  String get sellerProposalsErrDuplicate =>
      'You already have an open proposal for this service.';

  @override
  String get sellerProposalsErrTitle =>
      'This category already has a service with this name.';

  @override
  String get sellerProposalsErrAdvokatOnly =>
      'Only an advocate provides this service.';

  @override
  String get sellerProposalsErrOutdated =>
      'The service has been updated. Update the proposal and try again.';

  @override
  String get sellerProposalsErrSeller =>
      'Only advocates and lawyers can send proposals.';

  @override
  String get sellerProposalsErrConflict =>
      'The proposal changed in the meantime. Pull down to refresh.';

  @override
  String sellerProposalsCheckBy(String methods) {
    return 'Proof: $methods';
  }

  @override
  String sellerProposalsStageOf(String name) {
    return 'Stage: $name';
  }

  @override
  String get sellerProposalsAuthorTitle => 'Author share';

  @override
  String get sellerProposalsAuthorService => 'Your service';

  @override
  String sellerProposalsAuthorActive(String percent) {
    return 'Share active: $percent% of each sale';
  }

  @override
  String get sellerProposalsAuthorReady =>
      'Conditions met. Tezkor Himoya will switch the share on.';

  @override
  String sellerProposalsAuthorWaiting(String percent) {
    return 'Once the conditions are met, you get $percent% of each sale';
  }

  @override
  String sellerProposalsAuthorSellers(int n, int need) {
    return 'Lawyers offering it: $n / $need';
  }

  @override
  String sellerProposalsAuthorSales(int n, int need) {
    return 'Sales: $n / $need';
  }

  @override
  String get sellerProposalsAddTitle => 'Add a service';

  @override
  String get sellerProposalsAddCatalog => 'Choose from the catalogue';

  @override
  String get sellerProposalsAddCatalogText =>
      'Add a ready-made service and set your price';

  @override
  String get sellerProposalsAddOwn => 'Create my own service';

  @override
  String get sellerProposalsAddOwnText =>
      'Build a service the catalogue doesn\'t have. Once approved it goes live in the catalogue, and when colleagues sell it you get an author\'s share.';

  @override
  String sellerProposalsFixIn(String fields) {
    return 'Please fix: $fields.';
  }

  @override
  String sellerProposalsPriceMax(String max) {
    return 'The price can\'t exceed $max UZS';
  }

  @override
  String sellerProposalsDurationMax(int n) {
    return 'At most $n in this unit';
  }

  @override
  String sellerProposalsSectionNoItems(String names) {
    return 'No checklist item is linked to $names. Each stage needs at least one item.';
  }

  @override
  String get sellerProposalsSectionNoItemsShort => 'No items yet';

  @override
  String sellerProposalsSectionItems(int n) {
    return 'Items: $n';
  }

  @override
  String get sellerProposalsItemPickSection => 'Choose a stage';

  @override
  String get sellerProposalsItemFix => 'Open the item and fix it';

  @override
  String get sellerProposalsCategoryInactive =>
      'This category isn\'t active now. Choose another one.';

  @override
  String sellerProposalsListMax(int n) {
    return 'You can add up to $n';
  }

  @override
  String get sellerProposalsBenefitsTitle => 'What you get';

  @override
  String get sellerProposalsBenefitCatalogTitle =>
      'Your service in the catalogue';

  @override
  String get sellerProposalsBenefitCatalogText =>
      'Once approved, the service joins the Tezkor Himoya catalogue and is switched on in My services. Clients buy it from you.';

  @override
  String get sellerProposalsBenefitShareTitle => 'Author\'s share';

  @override
  String sellerProposalsBenefitShareText(String percent) {
    return 'When colleagues sell this service too, you get $percent% of every order.';
  }

  @override
  String get sellerProposalsBenefitShareTextPlain =>
      'When colleagues sell this service too, you get a share of every order.';

  @override
  String get sellerProposalsBenefitStartTitle => 'When the share starts';

  @override
  String sellerProposalsBenefitStartText(int sellers, int sales) {
    return 'Once at least $sellers colleagues switch the service on and $sales clients buy it. Track it in My service proposals.';
  }

  @override
  String get sellerProposalsBenefitStartTextPlain =>
      'Once enough colleagues switch the service on and clients buy it. Track it in My service proposals.';

  @override
  String get sellerServicesCfgLimitsTitle => 'Price limits';

  @override
  String get sellerServicesCfgLimitsLead =>
      'Tezkor Himoya works out the amounts and the status of each requirement.';

  @override
  String sellerServicesCfgLimitsRange(String min, String max) {
    return '$min – $max';
  }

  @override
  String sellerServicesCfgLimitsUpTo(String max) {
    return 'up to $max';
  }

  @override
  String sellerServicesCfgLimitsFrom(String min) {
    return 'from $min';
  }

  @override
  String get sellerServicesCfgLimitsMin => 'Lowest price (50%)';

  @override
  String get sellerServicesCfgLimitsMine => 'System price';

  @override
  String get sellerServicesCfgLimitsService => 'If you meet every requirement';

  @override
  String get sellerServicesCfgLimitsRecommended => 'Recommended price';

  @override
  String get sellerServicesCfgLimitsNoMin => 'No limit';

  @override
  String get sellerServicesCfgLimitsNoMax => 'Not set yet';

  @override
  String sellerServicesCfgLimitsDiscount(String pct) {
    return 'You may list at most $pct% below the system price.';
  }

  @override
  String get sellerServicesCfgLimitsNoBelow =>
      'You can\'t list below the system price.';

  @override
  String sellerServicesCfgLimitsGrowth(String pct) {
    return 'Meet the requirements and the system price grows by up to $pct% more.';
  }

  @override
  String sellerServicesCfgLimitsUnlock(String max) {
    return 'The price can rise to $max';
  }

  @override
  String get sellerServicesCfgLimitsReqTitle =>
      'Requirements for a higher price';

  @override
  String sellerServicesCfgLimitsReqCount(int met, int total) {
    return '$met of $total met';
  }

  @override
  String get sellerServicesCfgLimitsReqMet => 'Met';

  @override
  String get sellerServicesCfgLimitsReqUnmet => 'Not met';

  @override
  String get sellerServicesCfgLimitsReqUnknown => 'Not calculated yet';

  @override
  String get sellerServicesCfgLimitsNow => 'Now';

  @override
  String get sellerServicesCfgLimitsNeed => 'Needed';

  @override
  String get sellerServicesCfgLimitsNoCurrent => 'not calculated yet';

  @override
  String get sellerServicesCfgLimitsYes => 'Yes';

  @override
  String get sellerServicesCfgLimitsNo => 'No';

  @override
  String sellerServicesCfgLimitsYears(String n) {
    return '$n yrs';
  }

  @override
  String get sellerServicesCfgLimitsAnyOf =>
      'Meeting any one of these is enough:';

  @override
  String sellerServicesCfgLimitsAlt(int n) {
    return 'Option $n';
  }

  @override
  String sellerServicesCfgLimitsProgress(String n) {
    return '$n%';
  }

  @override
  String get sellerServicesCfgReqVerified => 'Verified profile';

  @override
  String get sellerServicesCfgReqExperience => 'Work experience';

  @override
  String get sellerServicesCfgReqLawyerExperience => 'Legal experience';

  @override
  String get sellerServicesCfgReqSectorExperience => 'Sector experience';

  @override
  String get sellerServicesCfgReqPerformance => 'Work results';

  @override
  String get sellerServicesCfgReqClientRating => 'Client rating';

  @override
  String get sellerServicesCfgReqRating => 'Rating';

  @override
  String get sellerServicesCfgReqOrders => 'Completed orders';

  @override
  String get sellerServicesCfgReqOther => 'Another criterion';

  @override
  String get sellerServicesCfgFieldWins => 'Wins';

  @override
  String get sellerServicesCfgFieldSuccessRate => 'Success, %';

  @override
  String get sellerServicesCfgFieldTotalCases => 'Total cases';

  @override
  String get sellerServicesCfgFieldReviews => 'Reviews';

  @override
  String get sellerServicesCfgFieldYears => 'Years';

  @override
  String get sellerServicesCfgFieldPartialWins => 'Partial wins';

  @override
  String get sellerServicesCfgFieldOrders => 'Orders';

  @override
  String get sellerServicesCfgFieldOther => 'Other measure';

  @override
  String get sellerServicesCfgExplanationTitle => 'Price explanation';

  @override
  String get sellerServicesCfgExplanationHint =>
      'What Tezkor Himoya said at the last save';

  @override
  String get sellerServicesCfgNegTitle => 'Allow price negotiation';

  @override
  String get sellerServicesCfgNegHint =>
      'When on, the client can offer a lower price before paying. An offer stays open for 24 hours.';

  @override
  String sellerServicesCfgNegMin(String price) {
    return 'Lowest negotiated price: $price';
  }

  @override
  String sellerServicesCfgNegRange(String max) {
    return 'A negotiated price never goes above the system price ($max).';
  }

  @override
  String get sellerServicesCfgNegRangeNoMax =>
      'A negotiated price never goes above the system price.';

  @override
  String get sellerServicesCfgNegActiveOnly =>
      'Works for an active service only.';

  @override
  String get sellerServicesCfgNegUnknown =>
      'The current choice is unknown. Saving writes this one.';

  @override
  String get sellerServicesCfgNegOn => 'Price negotiation is on';

  @override
  String get sellerServicesCfgRulesTitle => 'Extra rules';

  @override
  String get sellerServicesCfgRulesLead =>
      'Tick the rules Tezkor Himoya allows that you want to add to the service. The client sees them marked “The advocate\'s own rule”.';

  @override
  String sellerServicesCfgRulesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count selected',
    );
    return '$_temp0';
  }

  @override
  String get sellerServicesCfgRulesRead => 'Read the rule';

  @override
  String get sellerServicesCfgRulesUntitled => 'Untitled rule';

  @override
  String get sellerServicesCfgRulesNotSelectable =>
      'One of the chosen rules can\'t be added to this service. The list has been refreshed. Choose again and save.';

  @override
  String sellerServicesCfgRulesNotSelectableNamed(String list) {
    return 'These rules can\'t be added to the service: $list. The list has been refreshed. Choose again and save.';
  }

  @override
  String sellerServicesCfgGateTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rules not accepted',
      one: '$count rule not accepted',
    );
    return '$_temp0';
  }

  @override
  String get sellerServicesCfgGateText =>
      'You can\'t turn a service on until you accept them.';

  @override
  String get sellerServicesCfgGateAction => 'Review';

  @override
  String get sellerServicesCfgGateError =>
      'Couldn\'t load the rules status. It\'s checked again when you turn a service on.';

  @override
  String get sellerServicesCfgReviewLead =>
      'Each seller accepts the rules personally. While a new version isn\'t accepted, services can\'t be turned on.';

  @override
  String get sellerServicesCfgReviewDoneText =>
      'Services that were active before come back by themselves.';

  @override
  String sellerServicesCfgReviewDevice(String device) {
    return 'Acceptance is recorded with this device name: $device';
  }

  @override
  String get sellerServicesCfgOwnerRulesNote =>
      'The member has to accept new service rules personally. Until then the service can\'t be turned on.';

  @override
  String get sellerServicesCfgSearchHint => 'Search my services';

  @override
  String get sellerServicesCfgCardCatalogPrice => 'Catalog price';

  @override
  String sellerServicesCfgCardModifiers(String list) {
    return 'Affects the price: $list';
  }

  @override
  String get sellerServicesCfgModRegion => 'Region';

  @override
  String get sellerServicesCfgModExperience => 'Experience';

  @override
  String get sellerServicesCfgModSellerPremium => 'Strong results';

  @override
  String get sellerServicesCfgModRatingPremium => 'High rating';

  @override
  String get sellerServicesCfgModSectorPremium => 'Sector experience';

  @override
  String get sellerServicesCfgModReferral => 'Referral discount';

  @override
  String get sellerServicesCfgModDiscount => 'Discount';

  @override
  String get sellerServicesCfgTermsTitle => 'What the client is promised';

  @override
  String get sellerServicesCfgTermsLead =>
      'The client sees these terms on the service page.';

  @override
  String get sellerServicesCfgTermsDuration => 'Delivery time';

  @override
  String sellerServicesCfgTermsMinutes(String n) {
    return '$n min';
  }

  @override
  String sellerServicesCfgTermsHours(String n) {
    return '$n h';
  }

  @override
  String sellerServicesCfgTermsDays(String n) {
    return '$n days';
  }

  @override
  String sellerServicesCfgTermsBusinessDays(String n) {
    return '$n business days';
  }

  @override
  String sellerServicesCfgTermsWeeks(String n) {
    return '$n weeks';
  }

  @override
  String sellerServicesCfgTermsMonths(String n) {
    return '$n months';
  }

  @override
  String get sellerServicesCfgTermsStartAccept => 'after work starts';

  @override
  String get sellerServicesCfgTermsStartPayment => 'after payment';

  @override
  String get sellerServicesCfgTermsBusinessNote => 'Only business days count.';

  @override
  String get sellerServicesCfgTermsGuarantees => 'Guarantees';

  @override
  String get sellerServicesCfgTermsChecklist => 'What will be done';

  @override
  String get sellerServicesCfgTermsRequired => 'required';

  @override
  String get sellerServicesCfgTermsRules => 'Executor rules';

  @override
  String get sellerServicesCfgTermsRulesLead =>
      'You carry out the service under these rules.';

  @override
  String get sellerServicesCfgPreviewTitle => 'How the client sees it';

  @override
  String get sellerServicesCfgPreviewLead =>
      'This is how the service card looks on your profile. The price and note aren\'t saved yet.';

  @override
  String get sellerServicesCfgPreviewOrder => 'Order';

  @override
  String get sellerServicesCfgPreviewNoPrice => 'Price on request';

  @override
  String get sellerServicesCfgSystemPrice => 'System price';

  @override
  String get sellerServicesCfgFloorPrice => 'Lowest price (50%)';

  @override
  String sellerServicesCfgSystemPriceValue(String price) {
    return 'System price: $price';
  }

  @override
  String get sellerServicesCfgPriceLead =>
      'The system sets the price. You can only lower it.';

  @override
  String sellerServicesCfgUseSystemPrice(String price) {
    return 'Use the system price: $price';
  }

  @override
  String sellerServicesCfgPriceAboveSystem(String max) {
    return 'You can\'t set a price above the system price. The system price is $max.';
  }

  @override
  String get sellerServicesCfgPriceAboveSystemNoValue =>
      'You can\'t set a price above the system price.';

  @override
  String sellerServicesCfgPriceBelowFloor(String min) {
    return 'You can\'t set a price below 50% of the system price. The lowest price is $min.';
  }

  @override
  String get sellerServicesCfgPriceBelowFloorNoValue =>
      'You can\'t set a price below 50% of the system price.';

  @override
  String get sellerServicesCfgGrowthTitle => 'To raise your price';

  @override
  String sellerServicesCfgGrowthUpTo(String price) {
    return 'Meet them all and the system price becomes $price.';
  }

  @override
  String sellerServicesCfgGrowthCurrent(String pct) {
    return 'The requirements you meet already add $pct%.';
  }

  @override
  String sellerServicesCfgGrowthPlus(String pct) {
    return '+$pct%';
  }

  @override
  String sellerServicesCfgBandLine(String max, String min) {
    return 'System price: $max. Lowest price (50%): $min.';
  }

  @override
  String get sellerServicesV3Title => 'My services';

  @override
  String sellerServicesV3Count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count services',
      one: '$count service',
    );
    return '$_temp0';
  }

  @override
  String sellerServicesV3VisibleCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count visible to clients',
      zero: 'none visible to clients yet',
    );
    return '$_temp0';
  }

  @override
  String get sellerServicesV3AllVisible => 'all visible to clients';

  @override
  String get sellerServicesV3GroupHidden => 'Hidden from clients';

  @override
  String get sellerServicesV3GroupVisible => 'Visible to clients';

  @override
  String get sellerServicesV3GroupPaused => 'Paused';

  @override
  String get sellerServicesV3EmptyTitle => 'No services yet';

  @override
  String get sellerServicesV3EmptyText =>
      'Pick a service from the catalog and set a price. Then clients can order it from you.';

  @override
  String get sellerServicesV3NoPrice => 'No price yet';

  @override
  String sellerServicesV3Promoted(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Top of the list · $days more days',
      one: 'Top of the list · $days more day',
      zero: 'Top of the list',
    );
    return '$_temp0';
  }

  @override
  String get sellerServicesV3RulesTitle => 'New rules not accepted';

  @override
  String get sellerServicesV3RulesText =>
      'Clients won\'t see the service until you accept them.';

  @override
  String get sellerServicesV3RulesSoonText =>
      'If you don\'t accept them, clients may stop seeing the service.';

  @override
  String get sellerServicesV3RulesFix => 'Review and accept the rules';

  @override
  String get sellerServicesV3PriceText =>
      'Clients don\'t see a service without a price.';

  @override
  String get sellerServicesV3PriceCatalogText =>
      'This service has no price in the catalogue yet. Once it has one, clients will see it.';

  @override
  String get sellerServicesV3PriceFix => 'Set a price';

  @override
  String get sellerServicesV3InactiveTitle => 'Inactive';

  @override
  String get sellerServicesV3Activate => 'Turn on';

  @override
  String get sellerServicesV3CatalogOffTitle => 'Stopped in the catalog';

  @override
  String get sellerServicesV3CatalogOffText =>
      'Tezkor Himoya has stopped this service for now. It can\'t be edited.';

  @override
  String get sellerServicesV3UnverifiedTitle => 'Profile not verified';

  @override
  String get sellerServicesV3UnverifiedText =>
      'Clients will see the service once you\'re verified.';

  @override
  String get sellerServicesV3OtherTitle => 'Not visible to clients yet';

  @override
  String get sellerServicesV3OtherText => 'Contact support to find out why.';

  @override
  String get sellerServicesV3Support => 'Contact support';

  @override
  String get sellerServicesV3VerifyTitle => 'Your profile isn\'t verified yet';

  @override
  String get sellerServicesV3VerifyText =>
      'Clients will see your services once you\'re verified.';

  @override
  String get sellerServicesV3VerifyAction => 'Get verified';

  @override
  String get sellerServicesV3ActionPause => 'Pause';

  @override
  String get sellerServicesV3ActionHide => 'Make inactive';

  @override
  String get sellerServicesV3RemovePromo =>
      'This service is at the top of the list. If you delete it, the remaining days won\'t be returned.';

  @override
  String get sellerServicesV3StatusActiveHint => 'Clients see it and can order';

  @override
  String get sellerServicesV3StatusPausedHint => 'No new orders for now';

  @override
  String get sellerServicesV3StatusInactiveHint => 'Clients don\'t see it';

  @override
  String get sellerServicesV3ErrRules => 'Accept the service rules first.';

  @override
  String get sellerServicesV3SavedRulesPending =>
      'The service was saved but not turned on because the rules aren\'t accepted yet.';

  @override
  String get sellerServicesV3ConfigSaveFailed =>
      'The service was saved, but showing it to clients wasn\'t set up. Open the service and save it again.';

  @override
  String get sellerServicesV3ConfigOffFailed =>
      'The status was saved, but clients may still see the service. Try again a little later.';

  @override
  String get sellerServicesV3Close => 'Close';

  @override
  String get sellerServicesV3RulesSheetTitle => 'Service rules';

  @override
  String get sellerServicesV3RulesLead =>
      'To turn the service on, read each rule and tap \"I accept\".';

  @override
  String sellerServicesV3RulesPending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rules to accept',
      one: '$count rule to accept',
    );
    return '$_temp0';
  }

  @override
  String get sellerServicesV3RulesPendingText =>
      'Read each one. Your acceptance is recorded with the date and device.';

  @override
  String get sellerServicesV3RulesDone => 'All rules accepted';

  @override
  String get sellerServicesV3RulesDoneText =>
      'You can now turn the service on.';

  @override
  String get sellerServicesV3RulesEmpty =>
      'There are no rules to accept right now.';

  @override
  String sellerServicesV3RuleVersion(String version) {
    return 'Version $version';
  }

  @override
  String sellerServicesV3RuleSince(String date) {
    return 'In force since $date';
  }

  @override
  String sellerServicesV3RuleFrom(String date) {
    return 'Takes effect on $date';
  }

  @override
  String get sellerServicesV3RuleScopeService => 'This service';

  @override
  String get sellerServicesV3RuleScopeCategory => 'Service category';

  @override
  String get sellerServicesV3RuleScopeGlobal => 'All services';

  @override
  String get sellerServicesV3RuleAccepted => 'Accepted';

  @override
  String sellerServicesV3RuleAcceptedAt(String date) {
    return 'Accepted on $date';
  }

  @override
  String get sellerServicesV3RuleAccept => 'I accept';

  @override
  String get sellerServicesV3RuleShow => 'Show the text';

  @override
  String get sellerServicesV3RuleHide => 'Hide the text';

  @override
  String get sellerServicesV3RuleNoBody => 'No rule text was provided.';

  @override
  String get sellerServicesV3RuleAcceptFailed => 'Couldn\'t accept. Try again.';

  @override
  String get sellerServicesV3RulesReady => 'Done';

  @override
  String get sellerServicesV3CatalogLead =>
      'Pick a service you provide from the catalog.';

  @override
  String get sellerServicesV3SearchEmpty => 'No such service found.';

  @override
  String get sellerServicesV3LockTitle => 'Services open after verification';

  @override
  String get sellerServicesV3LockText =>
      'Once your account is verified, you\'ll add services and prices. Then clients can order from you.';

  @override
  String get sellerServicesV3AcceptAllTitle => 'Taking orders';

  @override
  String get sellerServicesV3AcceptAllOn =>
      'New orders and urgent requests come to you.';

  @override
  String get sellerServicesV3AcceptAllOff =>
      'You are paused. New orders and urgent requests won\'t come.';

  @override
  String get sellerServicesV3AcceptAllSavedOn => 'You are taking orders again';

  @override
  String get sellerServicesV3AcceptAllSavedOff =>
      'You are paused. No new orders will come.';

  @override
  String get sellerServicesV3PriceTitle => 'Price';

  @override
  String get sellerServicesV3PriceOwn => 'Your price';

  @override
  String get sellerServicesV3PriceClientPays => 'The client pays';

  @override
  String get sellerServicesV3PriceCatalogOwn =>
      'You haven\'t set a price. Clients see the catalogue price.';

  @override
  String get sellerServicesV3PriceChange => 'Change the price';

  @override
  String get sellerServicesV3RulesRow => 'Service rules';

  @override
  String get sellerServicesV3RulesView => 'View the rules';

  @override
  String get sellerServicesV3StateRules => 'Rules not accepted';

  @override
  String get sellerServicesV3LockRules =>
      'Accept the rules first to turn it on.';

  @override
  String get sellerServicesV3LockPrice => 'Set a price first to turn it on.';

  @override
  String get sellerServicesV3FilterEmpty => 'No services with this status';

  @override
  String get sellerServicesV3Chats => 'Chats for this service';

  @override
  String get sellerServicesV3ChatClient => 'Client';

  @override
  String get sellerServicesV3StatusTitle => 'Status';

  @override
  String get sellerServicesV3PageTitle => 'Service';

  @override
  String get sellerServicesV3RulesViewText => 'Requirements for this service';

  @override
  String get sellerServicesV3PlanText => 'When and how much you get paid';

  @override
  String get sellerServicesV3HistoryText => 'Changes to this service';

  @override
  String get sellerServicesV3ImproveText =>
      'Suggest how to improve this service';

  @override
  String get sellerServicesV3RemoveRow => 'Delete service';

  @override
  String sellerServicesV3PriceRange(String max, String min) {
    return 'The system price is $max. You can lower it to $min.';
  }

  @override
  String sellerServicesV3PriceMax(String max) {
    return 'The system price is $max. You can\'t set a higher price.';
  }

  @override
  String get sellerServicesV3PriceUseMax => 'Use the system price';

  @override
  String get sellerServicesV3TourTitle => 'Let me show you your services';

  @override
  String get sellerServicesV3TourText =>
      'Clients order from you through these services. I\'ll show you where everything is in a minute.';

  @override
  String get sellerServicesV3TourAccept =>
      'This switch is for your whole account. If you\'re busy or on holiday, turn it off: new orders and urgent requests will stop coming.';

  @override
  String get sellerServicesV3TourTabs =>
      'Services are grouped by status. Clients can\'t see the ones under «No price yet» and «Rules not accepted» yet. Fix those first.';

  @override
  String get sellerServicesV3TourRow =>
      'Tap a service. Its price, status and your chats with clients about it are there.';

  @override
  String get sellerServicesV3TourAdd =>
      'Add a new service with this button. Pick it from the catalogue and set your price.';

  @override
  String get sellerServicesV3CatalogPickArea => 'Which area is the service in?';

  @override
  String sellerServicesV3CatalogCount(int count) {
    return '$count services';
  }

  @override
  String get sellerServicesV3CatalogAdd => 'Add the service';

  @override
  String get sellerServicesV3CatalogInList =>
      'This service is already in My services';

  @override
  String get sellerServicesV3CatalogDocs => 'Documents needed';

  @override
  String get sellerServicesV3CatalogNoDocs => 'No documents needed';

  @override
  String get sellerServicesV3CatalogAbout => 'About the service';

  @override
  String get sellerServicesV3CatalogTerm => 'Completion time';

  @override
  String sellerServicesV3CatalogTermDays(String days) {
    return '$days days';
  }

  @override
  String get sellerServicesV3CatalogFormat => 'How it is provided';

  @override
  String get sellerServicesV3CatalogOnline => 'Online';

  @override
  String get sellerServicesV3CatalogOffline => 'In person';

  @override
  String get sellerServicesV3CatalogHybrid => 'Online and in person';

  @override
  String get sellerServicesV3CatalogWho => 'Who provides it';

  @override
  String get sellerServicesV3CatalogPrice => 'Price';

  @override
  String get sellerStatsTitle => 'My results';

  @override
  String get sellerStatsClients => 'Clients';

  @override
  String get sellerStatsOrders => 'Orders';

  @override
  String get sellerStatsRating => 'Rating';

  @override
  String get sellerStatsRatingNew => 'New';

  @override
  String sellerStatsClientsA11y(String count, int added) {
    return 'Clients: $count. New in the last 8 weeks: $added';
  }

  @override
  String sellerStatsOrdersA11y(String count, int recent) {
    return 'Orders: $count. In the last 8 weeks: $recent';
  }

  @override
  String sellerStatsRatingA11y(String rating, int reviews) {
    return 'Rating: $rating. Number of ratings: $reviews';
  }

  @override
  String get sellerStatsRatingNewA11y => 'Rating: not rated yet';

  @override
  String get sellerStatsRatingUnknownA11y => 'Rating: no data yet';

  @override
  String sellerStatsPageClientsRecent(int count) {
    return 'New clients in 8 weeks: $count';
  }

  @override
  String sellerStatsPageOrdersRecent(int count) {
    return 'Orders in 8 weeks: $count';
  }

  @override
  String get sellerStatsPageWeeksAgo => '8 weeks ago';

  @override
  String get sellerStatsPageThisWeek => 'This week';

  @override
  String get sellerStatsPageClientsList => 'Your clients';

  @override
  String get sellerStatsPageOrdersList => 'Your orders';

  @override
  String sellerStatsPageClientOrders(int count) {
    return 'Orders: $count';
  }

  @override
  String sellerStatsPageClientLast(String date) {
    return 'Latest: $date';
  }

  @override
  String get sellerStatsPageClientNoName => 'Client';

  @override
  String get sellerStatsPageClientsEmptyTitle => 'No clients yet';

  @override
  String get sellerStatsPageClientsEmptyText =>
      'Your clients will appear here after your first accepted order.';

  @override
  String get sellerStatsPageOrdersEmptyTitle => 'No orders yet';

  @override
  String get sellerStatsPageOrdersEmptyText =>
      'Accepted and paid orders will appear here.';

  @override
  String get sellerStatsPageRatingNote =>
      'Tezkor Himoya calculates the rating from client ratings, completed work, response speed and verified experience.';

  @override
  String get sellerStatsPageRatingNewNote =>
      'The rating will appear here once clients start rating your work.';

  @override
  String sellerStatsPageCappedNote(int count) {
    return 'The list shows the latest $count orders';
  }

  @override
  String get sellerStatsPageLocked =>
      'Your results open once your account is verified.';

  @override
  String sellerStatsPageOpenA11y(String title) {
    return '$title: details';
  }

  @override
  String get sellerStatsBreakdownTitle => 'How your rating is made';

  @override
  String get sellerStatsBreakdownLead =>
      'Your rating counts only real, paid and completed services. Lift the weaker factors to rise in the list.';

  @override
  String get sellerStatsFactorClientReviews => 'Client reviews';

  @override
  String get sellerStatsFactorCompletion => 'Completed orders';

  @override
  String get sellerStatsFactorAcceptance => 'Acceptance rate';

  @override
  String get sellerStatsFactorResponse => 'Response speed';

  @override
  String get sellerStatsFactorExperience => 'Verified experience';

  @override
  String get sellerStatsFactorAchievements => 'Verified achievements';

  @override
  String get sellerStatsFactorSla => 'Deadlines kept';

  @override
  String get sellerStatsFactorComplaints => 'Upheld complaints';

  @override
  String get sellerStatsFactorCancellations => 'Cancellations and no-answers';

  @override
  String get sellerStatsFactorOther => 'Another factor';

  @override
  String get sellerStatsHintClientReviews =>
      'Client reviews after paid services';

  @override
  String get sellerStatsHintCompletion =>
      'How many started orders were completed';

  @override
  String get sellerStatsHintAcceptance =>
      'How many orders sent to you were accepted';

  @override
  String get sellerStatsHintResponse => 'How fast you answer a new order';

  @override
  String get sellerStatsHintExperience =>
      'Category experience verified by the call center';

  @override
  String get sellerStatsHintAchievements =>
      'Full and partial wins verified by the call center';

  @override
  String sellerStatsWeight(String percent) {
    return 'weight $percent';
  }

  @override
  String sellerStatsFactorA11y(String factor, int score) {
    return '$factor: $score out of 100';
  }

  @override
  String get sellerStatsColdStart =>
      'Until you have enough reviews, the “Client reviews” share is scored from the other factors. Complete your first orders on time and well.';

  @override
  String get sellerStatsPenalties => 'Penalties';

  @override
  String get sellerStatsNoPenalties =>
      'No penalties. No upheld complaints or refunds.';

  @override
  String sellerStatsPenComplaints(int count) {
    return 'Upheld complaints: $count';
  }

  @override
  String sellerStatsPenRefunds(int count) {
    return 'Refunds: $count';
  }

  @override
  String sellerStatsPenPointsA11y(String points) {
    return '$points points taken off';
  }

  @override
  String get sellerStatsFactsTitle => 'Metrics';

  @override
  String get sellerStatsRanking => 'Ranking score';

  @override
  String get sellerStatsRankingNote =>
      'Your place in the specialist list depends on this score';

  @override
  String get sellerStatsCompleted => 'Completed orders';

  @override
  String sellerStatsCompletedValue(int done, int total) {
    return '$done / $total';
  }

  @override
  String get sellerStatsCompletedNote =>
      'How many closed orders were completed';

  @override
  String get sellerStatsResponse => 'Average response time';

  @override
  String sellerStatsMinutes(int count) {
    return '$count min';
  }

  @override
  String sellerStatsHours(String hours) {
    return '$hours h';
  }

  @override
  String get sellerStatsExperience => 'Verified experience';

  @override
  String sellerStatsYears(String years) {
    return '$years yr';
  }

  @override
  String get sellerStatsNoExperience => 'Not verified yet';

  @override
  String sellerStatsCalculatedAt(String date) {
    return 'Calculated $date';
  }

  @override
  String sellerStatsPolicy(String version) {
    return 'Rating rules v$version';
  }

  @override
  String sellerStatsStarsRowA11y(int stars, int count) {
    return '$stars stars: $count reviews';
  }

  @override
  String get sellerStatsReply => 'Your reply';

  @override
  String get sellerStatsOverview => 'Overview';

  @override
  String get sellerStatsTotalOrders => 'Total orders';

  @override
  String sellerStatsTotalRecent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+$count in 8 weeks',
    );
    return '$_temp0';
  }

  @override
  String get sellerStatsStageNew => 'New';

  @override
  String get sellerStatsStageActive => 'In progress';

  @override
  String get sellerStatsStageDone => 'Completed';

  @override
  String get sellerStatsStageCancelled => 'Cancelled';

  @override
  String get sellerStatsExpected => 'Expected amount';

  @override
  String sellerStatsExpectedNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'from $count orders in progress',
      one: 'from $count order in progress',
    );
    return '$_temp0';
  }

  @override
  String get sellerStatsCollected => 'Collected amount';

  @override
  String sellerStatsCollectedNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'from $count completed orders',
      one: 'from $count completed order',
    );
    return '$_temp0';
  }

  @override
  String sellerStatsCollectedShare(int percent) {
    return 'Collected $percent%';
  }

  @override
  String sellerStatsFreshSum(String sum) {
    return '$sum more in new orders';
  }

  @override
  String get sellerStatsMonthly => 'Monthly income';

  @override
  String get sellerStatsMonthlyNote => 'From completed orders';

  @override
  String get sellerStatsWeekly => 'Orders per week';

  @override
  String get sellerStatsAverage => 'Average order';

  @override
  String get sellerStatsDoneRate => 'Completion';

  @override
  String get sellerStatsEmptyChart => 'No data yet';

  @override
  String get sellerStatsMoneyNote =>
      'Amounts are the order price the client paid. Money due to you is in Payouts.';

  @override
  String get sellerStatsEarned => 'Income';

  @override
  String get sellerStatsDone => 'Completed';

  @override
  String get sellerStatsResponseShort => 'Response time';

  @override
  String sellerStatsMinShort(int n) {
    return '$n min';
  }

  @override
  String sellerStatsHourShort(String h) {
    return '$h h';
  }

  @override
  String sellerStatsEarnedA11y(String sum) {
    return 'Income: $sum. From completed orders';
  }

  @override
  String sellerStatsEarnedNetA11y(String sum) {
    return 'Income: $sum. What you receive after the commission';
  }

  @override
  String sellerStatsDoneA11y(String count) {
    return 'Completed orders: $count';
  }

  @override
  String sellerStatsResponseA11y(String time) {
    return 'Average response time: $time';
  }

  @override
  String get sellerStatsResponseNoneA11y =>
      'Average response time: no data yet';

  @override
  String get sellerStatsFactorWorkQuality => 'Work quality';

  @override
  String get sellerStatsFactorDocuments => 'Documents';

  @override
  String get sellerStatsHintWorkQuality =>
      'Completing orders, meeting deadlines and speed';

  @override
  String get sellerStatsHintDocuments =>
      'Required documents and a complete profile';

  @override
  String sellerStatsFactorScoreA11y(String label, String score) {
    return '$label: $score out of 5';
  }

  @override
  String get sellerStatsInitialReviews =>
      'No reviews yet, so a starting score is used.';

  @override
  String get sellerStatsInitialHistory =>
      'No completed orders yet, so a starting score is used.';

  @override
  String get sellerStatsSubInitial => 'starting';

  @override
  String sellerStatsDocsComplete(String percent) {
    return '$percent complete';
  }

  @override
  String get sellerStatsRulesRow => 'How the rating is calculated';

  @override
  String sellerStatsCapTitle(String value) {
    return 'Your rating is capped at $value';
  }

  @override
  String get sellerStatsCapText =>
      'Until all required documents are uploaded, your rating stays at this level. Upload the documents below.';

  @override
  String get sellerStatsTipsTitle => 'To raise your rating';

  @override
  String get sellerStatsTipRequired => 'Required';

  @override
  String get sellerStatsTipIdentity => 'Identity verification';

  @override
  String get sellerStatsTipIdentityText => 'Verify your identity with MyID';

  @override
  String get sellerStatsTipLicense => 'Licence or certificate';

  @override
  String get sellerStatsTipLicenseText => 'Upload your licence or certificate';

  @override
  String get sellerStatsTipQualification =>
      'Diploma and qualification documents';

  @override
  String get sellerStatsTipQualificationText =>
      'Upload your diploma and certificates';

  @override
  String get sellerStatsTipExperience => 'Verified work experience';

  @override
  String get sellerStatsTipExperienceText =>
      'Add your experience and send it for review';

  @override
  String get sellerStatsTipProfile => 'Profile details';

  @override
  String get sellerStatsTipProfileText => 'Complete your profile';

  @override
  String get sellerStatsTipServices => 'Priced services';

  @override
  String get sellerStatsTipServicesText => 'Set prices for your services';

  @override
  String get sellerTourTitle => 'Let me show you around your workspace';

  @override
  String get sellerTourText =>
      'I\'ll show you the most useful places. It takes less than a minute.';

  @override
  String get sellerTourTextLimited =>
      'First, get verified. I\'ll show you where to start.';

  @override
  String get sellerTourStart => 'Show me';

  @override
  String get sellerTourNext => 'Next';

  @override
  String get sellerTourDone => 'Got it';

  @override
  String get sellerTourBalanceText =>
      'This is your total balance in Tezkor Himoya. It shows how much you have earned.';

  @override
  String get sellerTourAiText =>
      'This is TH AI, your assistant. It answers any question you have and speeds up your work.';

  @override
  String get sellerTourSectionsText =>
      'These are your work tools. Open your clients, tasks and files with one tap.';

  @override
  String get sellerTourVerifyText =>
      'First, get verified. Complete the steps and send them for review. Once you are verified, clients can order from you.';

  @override
  String get sellerTourPrepText =>
      'While you wait for review, complete your profile. Clients will see your working hours and experience.';

  @override
  String get sellerTourOrdersTabText =>
      'Client orders arrive here. Open a new order to accept or decline it.';

  @override
  String get sellerTourServicesTabText =>
      'Your services live here. Set what work you do and at what price.';

  @override
  String get sellerV3KitTabServices => 'My services';

  @override
  String get sellerV3KitLockOrdersTitle => 'Orders open after verification';

  @override
  String get sellerV3KitLockOrdersText =>
      'Once your account is verified, clients can place orders with you. Finish the remaining steps.';

  @override
  String get sellerV3KitLockChatsTitle => 'Messages open after verification';

  @override
  String get sellerV3KitLockChatsText =>
      'Once your account is verified, you will chat with clients here.';

  @override
  String get sellerV3KitLockChatsClosedTitle => 'Messages are closed for now';

  @override
  String get sellerV3KitLockChatsClosedText =>
      'Messages are temporarily closed for your account. If you have questions, contact support.';

  @override
  String get sellerV3KitLockSupportAction => 'Contact support';

  @override
  String get sellerV3KitLockAiTitle => 'TH AI opens after verification';

  @override
  String get sellerV3KitLockAiText =>
      'Once your account is verified, TH AI will help with questions about your cases and the law. Finish the remaining steps.';

  @override
  String get sellerWorkTitle => 'Requests';

  @override
  String get sellerWorkMyCases => 'My cases';

  @override
  String get sellerWorkNotAvailable => 'This section isn\'t available to you.';

  @override
  String get sellerWorkFileUnavailable =>
      'This file can\'t be opened in the app.';

  @override
  String get sellerWorkRemove => 'Remove';

  @override
  String get sellerWorkAccept => 'Accept';

  @override
  String get sellerWorkDecline => 'Decline';

  @override
  String get sellerWorkAccepted => 'Accepted';

  @override
  String get sellerWorkDeclined => 'Declined';

  @override
  String get sellerWorkOrderTaken => 'Another provider already took this order';

  @override
  String get sellerWorkOrderExpired =>
      'The time to respond has passed. The order will go to another specialist';

  @override
  String get sellerWorkOrderForbidden =>
      'You aren\'t allowed to work on this order';

  @override
  String get sellerWorkRespondOver => 'Response time is over';

  @override
  String get sellerWorkDeclineLead =>
      'Pick a reason. The client never sees it; it\'s for analytics only.';

  @override
  String get sellerWorkDeclineNote => 'Note (optional)';

  @override
  String get sellerWorkDeclineNoteRequired => 'Note (required)';

  @override
  String get sellerWorkDeclineNotePh => 'Explain briefly…';

  @override
  String get sellerWorkReasonCapacityOrConflict =>
      'No capacity or a conflict of interest';

  @override
  String get sellerWorkReasonConflictOfInterest => 'Conflict of interest';

  @override
  String get sellerWorkReasonNotMySpecialization => 'Not my specialization';

  @override
  String get sellerWorkReasonBusy => 'Busy';

  @override
  String get sellerWorkReasonRegionFar => 'Region too far';

  @override
  String get sellerWorkReasonPriceMismatch => 'Price does not fit';

  @override
  String get sellerWorkReasonDocumentsInsufficient => 'Documents insufficient';

  @override
  String get sellerWorkReasonPriorDispute => 'Prior dispute with this client';

  @override
  String get sellerWorkReasonSickOrVacation => 'Sick / vacation';

  @override
  String get sellerWorkReasonOther => 'Other';

  @override
  String get sellerWorkOfferTitle => 'Order offer';

  @override
  String get sellerWorkOfferGone => 'This offer is no longer available';

  @override
  String get sellerWorkOfferGoneText =>
      'The order may have been taken or closed.';

  @override
  String get sellerWorkOpenOrder => 'Open the order';

  @override
  String get sellerWorkFactService => 'Service';

  @override
  String get sellerWorkFactArea => 'Practice area';

  @override
  String get sellerWorkFactRegion => 'Region';

  @override
  String get sellerWorkFactCreated => 'Created';

  @override
  String get sellerWorkFactDeadline => 'Answer by';

  @override
  String get sellerWorkStageNew => 'New';

  @override
  String get sellerWorkStageActive => 'Active';

  @override
  String get sellerWorkStageCompleted => 'Completed';

  @override
  String get sellerWorkEmptyTab => 'Nothing in this section';

  @override
  String get sellerWorkOrderTitle => 'Order';

  @override
  String get sellerWorkOrderMissingTitle => 'Order not found';

  @override
  String get sellerWorkOrderMissingText =>
      'Orders without a confirmed payment are not visible to the specialist. Once the payment is confirmed, the order opens here.';

  @override
  String get sellerWorkPhasePending => 'Awaiting payment';

  @override
  String get sellerWorkPhasePaid => 'Paid';

  @override
  String get sellerWorkPhaseInProgress => 'In progress';

  @override
  String get sellerWorkPhaseReview => 'Cancellation under review';

  @override
  String get sellerWorkPhaseCompleted => 'Completed';

  @override
  String get sellerWorkPhaseRated => 'Rated';

  @override
  String get sellerWorkPhaseCancelled => 'Cancelled';

  @override
  String get sellerWorkPhaseAccepting => 'Waiting for your answer';

  @override
  String get sellerWorkResolutionNote =>
      'The call center\'s decision on this order is pending.';

  @override
  String get sellerWorkNegTitle => 'Price negotiation';

  @override
  String get sellerWorkNegLeadSeller =>
      'The client offered a different price. Accept it, name your own, or decline.';

  @override
  String get sellerWorkNegLeadSellerDone =>
      'Your answer was sent to the client. The outcome will show here.';

  @override
  String get sellerWorkNegCurrentPrice => 'Current price';

  @override
  String get sellerWorkNegClientOffer => 'Client\'s offer';

  @override
  String get sellerWorkNegCounterOffer => 'Specialist\'s offer';

  @override
  String get sellerWorkNegStateProposed => 'Waiting for an answer';

  @override
  String get sellerWorkNegStateCountered =>
      'The specialist offered their own price';

  @override
  String get sellerWorkNegStateAccepted => 'Agreed';

  @override
  String get sellerWorkNegStateRejected => 'Declined';

  @override
  String get sellerWorkNegStateExpired => 'Expired';

  @override
  String get sellerWorkNegAccept => 'Accept';

  @override
  String get sellerWorkNegCounter => 'Offer my price';

  @override
  String get sellerWorkNegReject => 'Decline';

  @override
  String get sellerWorkNegCounterLabel => 'Your price';

  @override
  String sellerWorkNegCounterHint(String max) {
    return 'The system price is $max. You can\'t go above it.';
  }

  @override
  String get sellerWorkNegCounterHintNoMax =>
      'Write your new price for the client.';

  @override
  String sellerWorkNegCounterHintRange(String min, String max) {
    return 'Allowed price: from $min to $max.';
  }

  @override
  String get sellerWorkNegResponseNotePh =>
      'For example: the scope is large, this is my final price';

  @override
  String get sellerWorkNegSendCounter => 'Send the price';

  @override
  String sellerWorkNegExpiresAt(String date) {
    return 'Answer by $date';
  }

  @override
  String get sellerWorkNegErrRequired => 'Enter a price.';

  @override
  String get sellerWorkNegErrPositive => 'The price must be above 0.';

  @override
  String sellerWorkNegErrAboveMax(String max) {
    return 'The price can\'t be above the system price ($max).';
  }

  @override
  String get sellerWorkNegErrAboveMaxNoValue =>
      'The price can\'t be above the system price.';

  @override
  String sellerWorkNegErrRange(String min, String max) {
    return 'The price must be between $min and $max.';
  }

  @override
  String get sellerWorkNegErrRangeNoValue =>
      'The price must be within the allowed range.';

  @override
  String sellerWorkNegErrBelowMin(String min) {
    return 'The price must be at least $min.';
  }

  @override
  String get sellerWorkNegErrExpired => 'The offer has expired.';

  @override
  String get sellerWorkNegErrNotAvailable =>
      'Price negotiation is turned off for this service.';

  @override
  String get sellerWorkNegErrAlreadyOpen =>
      'An offer is already waiting for an answer. Wait for it first.';

  @override
  String get sellerWorkNegErrAlreadyResolved =>
      'This offer has already been answered. The details were updated.';

  @override
  String get sellerWorkNegErrRespond =>
      'Couldn\'t send the answer. Please try again.';

  @override
  String get sellerWorkStartTitle => 'Start the work';

  @override
  String get sellerWorkStartWhatTitle => 'What happens when you start';

  @override
  String get sellerWorkStartWhatChecklist => 'The checklist stays as it is';

  @override
  String get sellerWorkStartWhatChat => 'The service chat opens';

  @override
  String get sellerWorkStartWhatDeadline => 'The deadline starts';

  @override
  String get sellerWorkStartWhatNotify => 'The client is notified';

  @override
  String sellerWorkStartDuration(String duration) {
    return 'Delivery time: $duration';
  }

  @override
  String get sellerWorkStartConfirmTitle => 'Start the work now?';

  @override
  String get sellerWorkStartConfirm => 'Yes, start';

  @override
  String get sellerWorkStartDoneTitle => 'Work started';

  @override
  String sellerWorkStartDoneDue(String date) {
    return 'Due: $date.';
  }

  @override
  String get sellerWorkStartError =>
      'Couldn\'t start the work. Please try again.';

  @override
  String sellerWorkDurationMinute(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n minutes',
      one: '$n minute',
    );
    return '$_temp0';
  }

  @override
  String sellerWorkDurationHour(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n hours',
      one: '$n hour',
    );
    return '$_temp0';
  }

  @override
  String sellerWorkDurationDay(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n days',
      one: '$n day',
    );
    return '$_temp0';
  }

  @override
  String sellerWorkDurationWeek(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n weeks',
      one: '$n week',
    );
    return '$_temp0';
  }

  @override
  String sellerWorkDurationMonth(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n months',
      one: '$n month',
    );
    return '$_temp0';
  }

  @override
  String get sellerWorkDurationBusiness => 'working days (Mon–Fri)';

  @override
  String get sellerWorkDurationCalendar => 'calendar days';

  @override
  String get sellerWorkDurationStarts =>
      'The deadline counts from the moment the specialist starts the work.';

  @override
  String get sellerWorkChecklistTitle => 'Checklist';

  @override
  String get sellerWorkChecklistLead =>
      'Finish each item or skip it with a reason. The client sees every change right away.';

  @override
  String sellerWorkChecklistProgress(int done, int total) {
    return '$done of $total done';
  }

  @override
  String sellerWorkChecklistProgressRequired(int done, int total) {
    return 'Required: $done of $total';
  }

  @override
  String get sellerWorkChecklistLocked =>
      'The order is completed. The checklist no longer changes.';

  @override
  String get sellerWorkChecklistPaused =>
      'Items can\'t be changed while the cancellation request is under review.';

  @override
  String get sellerWorkChecklistStatusPending => 'Pending';

  @override
  String get sellerWorkChecklistStatusDone => 'Done';

  @override
  String get sellerWorkChecklistStatusSkipped => 'Skipped with a reason';

  @override
  String get sellerWorkChecklistMarkRequired => 'Required';

  @override
  String get sellerWorkChecklistMarkComment => 'Comment needed';

  @override
  String get sellerWorkChecklistMarkFile => 'File needed';

  @override
  String get sellerWorkChecklistMarkImage => 'Photo needed';

  @override
  String get sellerWorkChecklistStatusLabel => 'Status';

  @override
  String get sellerWorkChecklistOptDone => 'Done';

  @override
  String get sellerWorkChecklistOptSkip => 'Skip';

  @override
  String get sellerWorkChecklistOptPending => 'Not done yet';

  @override
  String get sellerWorkChecklistComment => 'Comment';

  @override
  String get sellerWorkChecklistCommentRequired => 'Comment (required)';

  @override
  String get sellerWorkChecklistReason => 'Reason for skipping (required)';

  @override
  String get sellerWorkChecklistCommentPh =>
      'For example: contract checked, 3 risks found';

  @override
  String get sellerWorkChecklistReasonPh =>
      'For example: the client did not provide this document';

  @override
  String get sellerWorkChecklistFiles => 'Files';

  @override
  String get sellerWorkChecklistImages => 'Photos';

  @override
  String get sellerWorkChecklistAttach => 'Attach a file';

  @override
  String get sellerWorkChecklistAttachImage => 'Add photo';

  @override
  String sellerWorkChecklistFilesHint(int mb) {
    return 'Files are also posted to the order chat. Up to $mb MB each.';
  }

  @override
  String sellerWorkChecklistUploadHint(int mb) {
    return 'Each file up to $mb MB.';
  }

  @override
  String get sellerWorkChecklistNoRoom =>
      'Attaching files needs the order chat.';

  @override
  String get sellerWorkChecklistNeedReason =>
      'Write a reason to skip this item.';

  @override
  String get sellerWorkChecklistNeedComment => 'This item needs a comment.';

  @override
  String get sellerWorkChecklistNeedFile =>
      'Attach at least one file to this item.';

  @override
  String get sellerWorkChecklistNeedImage =>
      'Add at least one photo for this item.';

  @override
  String get sellerWorkChecklistNoSkipRequired =>
      'A required item can\'t be skipped. Complete it.';

  @override
  String sellerWorkChecklistSaved(String title) {
    return '“$title” saved';
  }

  @override
  String get sellerWorkChecklistSaveError =>
      'Couldn\'t save the item. Please try again.';

  @override
  String sellerWorkTooBig(int mb) {
    return 'Files over $mb MB weren\'t added.';
  }

  @override
  String get sellerWorkSupTitle => 'Request a supplemental payment';

  @override
  String get sellerWorkSupRule24h =>
      'The request is valid for 24 hours. The client pays it with Click or ATMOS.';

  @override
  String get sellerWorkSupRulePause => 'Work pauses until it\'s confirmed.';

  @override
  String get sellerWorkSupRuleIncrease =>
      'Only extras set by Tezkor Himoya; the new total must be higher than what was paid.';

  @override
  String get sellerWorkSupAlreadyPaid => 'Options the client already paid for';

  @override
  String get sellerWorkSupNoOptions =>
      'No extra options are left for this service.';

  @override
  String get sellerWorkSupPickTitle => 'Choose extra options';

  @override
  String get sellerWorkSupPaidTotal => 'Already paid';

  @override
  String get sellerWorkSupNewTotal => 'New total';

  @override
  String get sellerWorkSupNoteLabel => 'Note to the client';

  @override
  String get sellerWorkSupNotePh => 'Briefly explain why the option is needed';

  @override
  String get sellerWorkSupSubmit => 'Send request';

  @override
  String get sellerWorkSupSent =>
      'Supplemental payment request sent. The client pays it with Click or ATMOS.';

  @override
  String get sellerWorkSupError => 'Couldn\'t send the request. Try again.';

  @override
  String get sellerWorkSupOptionsFailed => 'Couldn\'t load the options.';

  @override
  String get sellerWorkSupQuoteFailed => 'Couldn\'t calculate the price.';

  @override
  String get sellerWorkSupPending => 'Supplemental payment pending';

  @override
  String get sellerWorkSupPendingSeller =>
      'The client pays with Click or ATMOS. Work is paused until the payment goes through. The request is valid for 24 hours.';

  @override
  String get sellerWorkSupApproved => 'Supplemental payment confirmed';

  @override
  String get sellerWorkSupApprovedText =>
      'The new total is in effect and work continues.';

  @override
  String get sellerWorkSupRejected => 'Supplemental payment rejected';

  @override
  String get sellerWorkSupRejectedText =>
      'Work continues on the original terms.';

  @override
  String get sellerWorkSupEscalated =>
      'Supplemental payment passed to an operator';

  @override
  String get sellerWorkSupEscalatedText =>
      'It wasn\'t confirmed within 24 hours. An operator will now sort it out.';

  @override
  String get sellerWorkSupExpired => 'Supplemental payment expired';

  @override
  String get sellerWorkSupExpiredText =>
      'The request wasn\'t confirmed within 24 hours.';

  @override
  String get sellerWorkSupCancelled => 'Supplemental payment cancelled';

  @override
  String get sellerWorkSupCancelledText =>
      'An operator replaced or cancelled the request.';

  @override
  String get sellerWorkSupOptions => 'Extra options';

  @override
  String get sellerWorkSupAmount => 'Extra amount';

  @override
  String sellerWorkSupExpiresAt(String date) {
    return 'Valid until $date';
  }

  @override
  String get sellerWorkPausedHint =>
      'Work is paused until the supplemental payment is confirmed';

  @override
  String get sellerWorkCompleteTitle => 'Complete with a result';

  @override
  String get sellerWorkCompleteLead =>
      'Write the result for the client or attach a file. Completion opens the client\'s 15-minute rating window.';

  @override
  String get sellerWorkCompleteTextLabel => 'Result text';

  @override
  String get sellerWorkCompleteTextPh =>
      'For example: consultation done, written conclusion prepared and attached';

  @override
  String get sellerWorkCompleteFilesLabel => 'Result files';

  @override
  String get sellerWorkCompleteNoRoom =>
      'The order chat must be open to attach files. Describe the result in text.';

  @override
  String sellerWorkCompleteFilesHint(int n, int mb) {
    return 'Up to $n files, $mb MB each. Files are also posted to the order chat.';
  }

  @override
  String get sellerWorkCompleteRequired =>
      'To complete, write the result or attach a file.';

  @override
  String get sellerWorkCompleteCaption => 'Work result';

  @override
  String get sellerWorkCompleteConfirm => 'Complete with result';

  @override
  String get sellerWorkCompleteError => 'Couldn\'t complete. Try again.';

  @override
  String get sellerWorkCompletePendingTitle =>
      'Finish the required items before completing';

  @override
  String sellerWorkCompletePendingCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other:
          '$n required items are still neither done nor skipped with a reason.',
      one: '$n required item is still neither done nor skipped with a reason.',
    );
    return '$_temp0';
  }

  @override
  String sellerWorkCompleteBlockedItem(int n) {
    return 'Item $n';
  }

  @override
  String get sellerWorkCompleteDone => 'The order was completed';

  @override
  String get sellerWorkCompleteDoneTitle => 'Result delivered';

  @override
  String get sellerWorkCompleteDoneText =>
      'The client will review the result and rate your work.';

  @override
  String get sellerWorkCancelProblemTitle => 'Something wrong?';

  @override
  String get sellerWorkCancelProblemLead =>
      'If the work can\'t continue, ask to cancel. An operator will review it.';

  @override
  String get sellerWorkCancelRequest => 'Ask to cancel';

  @override
  String get sellerWorkCancelDialogTitle => 'Ask to cancel the order';

  @override
  String get sellerWorkCancelDialogLead =>
      'You can\'t cancel paid work yourself. Describe the reason in detail. An operator will review it, and the deadline is paused until a decision.';

  @override
  String get sellerWorkCancelReasonPh =>
      'For example: the client won\'t share the documents I need, I asked three times';

  @override
  String sellerWorkCancelReasonShort(int n) {
    return 'Describe the reason in more detail: at least $n characters.';
  }

  @override
  String get sellerWorkCancelSubmit => 'Send the request';

  @override
  String get sellerWorkCancelReviewTitle => 'Cancellation request under review';

  @override
  String get sellerWorkCancelReviewSeller =>
      'Your request went to an operator. The deadline is paused until a decision.';

  @override
  String get sellerWorkCancelReviewReason => 'Reason';

  @override
  String sellerWorkCancelReviewSent(String date) {
    return 'Sent $date';
  }

  @override
  String get sellerWorkCancelResolvedNote => 'Operator\'s note';

  @override
  String sellerWorkCancelNewPrice(String price) {
    return 'New price: $price';
  }

  @override
  String get sellerWorkOutcomeContinue => 'The work continues.';

  @override
  String get sellerWorkOutcomeNewPrice => 'A new price was set for the order.';

  @override
  String get sellerWorkOutcomeCancel => 'The order was cancelled.';

  @override
  String get sellerWorkOutcomeReassign =>
      'The order was reassigned to another provider.';

  @override
  String get sellerWorkOutcomeRefund => 'A refund has been started.';

  @override
  String get sellerWorkOutcomeOther =>
      'See the order for the details of the decision.';

  @override
  String get sellerWorkCancelGroupChatText =>
      'The decision is discussed in a separate chat. The main chat stays as it is.';

  @override
  String get sellerWorkCancelOpenGroupChat => 'Open the chat with the operator';

  @override
  String get sellerWorkCancelDiscussionClosed =>
      'The call center closed the discussion. You can read the history but not send new messages.';

  @override
  String get sellerWorkCancelDiscussionHistory => 'Discussion history';

  @override
  String get sellerWorkCancelOrderTitle => 'Cancel the order';

  @override
  String get sellerWorkCancelOrderLead =>
      'The order will be cancelled. We will tell you the next steps for the payment separately.';

  @override
  String get sellerWorkCancelOrderConfirm => 'Yes, cancel';

  @override
  String get sellerWorkResultTitle => 'Work result';

  @override
  String get sellerWorkFactClient => 'Client';

  @override
  String get sellerWorkFactPhone => 'Phone';

  @override
  String get sellerWorkPhoneHidden => 'Hidden';

  @override
  String get sellerWorkPhoneAfterPayment => 'Opens after payment';

  @override
  String get sellerWorkPhoneServiceClosed => 'Hidden after the service ended';

  @override
  String get sellerWorkFactPackage => 'Package';

  @override
  String get sellerWorkFactChannel => 'Contact';

  @override
  String get sellerWorkFactContactSpeed => 'Contact speed';

  @override
  String get sellerWorkFactTime => 'Convenient time';

  @override
  String get sellerWorkFactOrdered => 'Ordered';

  @override
  String get sellerWorkFactStarted => 'Work started';

  @override
  String get sellerWorkFactDue => 'Due';

  @override
  String get sellerWorkFactCompleted => 'Completed';

  @override
  String get sellerWorkFactDuration => 'Delivery time';

  @override
  String get sellerWorkFactOptions => 'Selected options';

  @override
  String get sellerWorkChannelChat => 'Chat';

  @override
  String get sellerWorkChannelAudio => 'Audio call';

  @override
  String get sellerWorkChannelVideo => 'Video call';

  @override
  String get sellerWorkChannelMeeting => 'Meeting';

  @override
  String get sellerWorkOpenChat => 'Open chat';

  @override
  String get sellerWorkViewChat => 'View chat';

  @override
  String get sellerWorkUrgentEmptyTitle => 'No cases yet';

  @override
  String get sellerWorkUrgentEmptyText =>
      'As soon as you are put on a Tezkor Advokat request, it shows up here.';

  @override
  String get sellerWorkUrgentUnavailable =>
      'Urgent cases aren\'t available to you.';

  @override
  String get sellerWorkKindVideoConsultation =>
      'Video consultation with an advocate';

  @override
  String get sellerWorkKindExpressVideoConsultation =>
      'Urgent legal advice by video call';

  @override
  String get sellerWorkKindTrafficAccidentConsultation =>
      'Road-accident consultation';

  @override
  String get sellerWorkKindChatConsultation => 'Consultation over chat';

  @override
  String get sellerWorkKindSecondOpinionSingle =>
      'Second opinion — one advocate';

  @override
  String get sellerWorkKindSecondOpinionGroup =>
      'Second opinion — panel of advocates';

  @override
  String get sellerWorkKindUrgentConsultation => 'Urgent consultation';

  @override
  String get sellerWorkUrgentReadOnly => 'Read-only';

  @override
  String get sellerWorkUrgentJoinMeeting => 'Join the meeting';

  @override
  String get sellerWorkUrgentJoinPending =>
      'The meeting opens here once the operator starts it.';

  @override
  String sellerWorkUrgentScheduledFor(String when) {
    return 'Scheduled for $when';
  }

  @override
  String get sellerWorkUrgentScheduledLabel => 'Scheduled for';

  @override
  String get sellerWorkUrgentClientHidden => 'Client name withheld';

  @override
  String get sellerWorkUrgentNoNeed => 'The client left no description';

  @override
  String get sellerWorkUrgentDirections => 'Practice areas';

  @override
  String get sellerWorkUrgentAttachments => 'Attachments';

  @override
  String get sellerWorkUrgentVoice => 'Voice message';

  @override
  String sellerWorkUrgentSeconds(int n) {
    return '${n}s';
  }

  @override
  String get sellerWorkUrgentPanel => 'Advocate panel';

  @override
  String sellerWorkUrgentLawyerCount(int n) {
    return '$n advocates';
  }

  @override
  String get sellerWorkUrgentOperator => 'Advocate on duty';

  @override
  String get sellerWorkUrgentAssigned => 'Assigned advocate';

  @override
  String sellerWorkUrgentMinutes(int n) {
    return '$n minutes';
  }

  @override
  String get sellerWorkUrgentResult => 'Result';

  @override
  String get sellerWorkUrgentNextAction => 'Next step';

  @override
  String get sellerWorkUrgentSla => 'Response deadline';

  @override
  String get sellerWorkUrgentSlaOver => 'Overdue';

  @override
  String get sellerWorkUrgentCompleteChat => 'Complete chat';

  @override
  String get sellerWorkUrgentCompleteConfirm =>
      'Complete this chat? No new messages can be sent afterwards.';

  @override
  String get sellerWorkUrgentCompleteSummary => 'Summary';

  @override
  String get sellerWorkUrgentCompleteSummaryPh =>
      'The group chat consultation is finished.';

  @override
  String get sellerWorkUrgentCompleted => 'Chat completed';

  @override
  String get sellerWorkUrgentJoinFailed => 'Couldn\'t join the meeting.';

  @override
  String get sellerWorkStatusOpenPool => 'In the pool';

  @override
  String get sellerWorkStatusClaimed => 'Claimed';

  @override
  String get sellerWorkStatusScheduled => 'Scheduled';

  @override
  String get sellerWorkStatusInProgress => 'In progress';

  @override
  String get sellerWorkStatusMeetingActive => 'Meeting live';

  @override
  String get sellerWorkStatusCompleted => 'Completed';

  @override
  String get sellerWorkStatusCancelled => 'Cancelled';

  @override
  String get sellerWorkStatusExpired => 'Expired';

  @override
  String get sellerWorkStatusNew => 'New';

  @override
  String get sellerWorkStatusActive => 'Active';

  @override
  String get sellerWorkStatusInvestigation => 'Investigation';

  @override
  String get sellerWorkStatusCourt => 'Court';

  @override
  String get sellerWorkStatusAppeal => 'Appeal';

  @override
  String get sellerWorkStatusArchived => 'Archived';

  @override
  String get sellerWorkOrderNew => 'New';

  @override
  String get sellerWorkOrderWaitingInfo => 'Waiting for details';

  @override
  String get sellerWorkOrderWaitingDocs => 'Waiting for documents';

  @override
  String get sellerWorkOrderWaitingPayment => 'Awaiting payment';

  @override
  String get sellerWorkOrderFullPaymentRequired => 'Awaiting full payment';

  @override
  String get sellerWorkOrderPending => 'Awaiting the specialist';

  @override
  String get sellerWorkOrderCancellationReview => 'Cancellation under review';

  @override
  String get sellerWorkOrderSellerSelection => 'Choosing a performer';

  @override
  String get sellerWorkOrderSentToSeller => 'Sent to the performer';

  @override
  String get sellerWorkOrderPaid => 'Paid';

  @override
  String get sellerWorkOrderAccepted => 'Accepted';

  @override
  String get sellerWorkOrderStarted => 'Work started';

  @override
  String get sellerWorkOrderInProgress => 'In progress';

  @override
  String get sellerWorkOrderResultReady => 'Result ready';

  @override
  String get sellerWorkOrderQualityCheck => 'Quality check';

  @override
  String get sellerWorkOrderDelivered => 'Delivered';

  @override
  String get sellerWorkOrderClientConfirmation =>
      'Waiting for the client\'s confirmation';

  @override
  String get sellerWorkOrderCompleted => 'Completed';

  @override
  String get sellerWorkOrderRated => 'Rated';

  @override
  String get sellerWorkOrderLost => 'Did not go ahead';

  @override
  String get sellerWorkOrderCancelled => 'Cancelled';

  @override
  String get sellerWorkOrderDeclined => 'Declined';

  @override
  String get sellerWorkOrderResolutionRequired => 'Awaiting a decision';

  @override
  String get sellerWorkOrderRefundPending => 'Refund in progress';

  @override
  String get sellerWorkOrderRefunded => 'Refunded';

  @override
  String get sellerWorkOrderPartlyRefunded => 'Partially refunded';

  @override
  String get sellerWorkOrderReassigned => 'Passed to another specialist';

  @override
  String get sellerWorkDocTitle => 'Document request';

  @override
  String get sellerWorkDocEmpty => 'No requests yet';

  @override
  String get sellerWorkDocEmptyText =>
      'Requests will appear here once a client chooses \"Prepare with a lawyer\".';

  @override
  String get sellerWorkDocPoolEmpty => 'No open requests right now.';

  @override
  String get sellerWorkDocBadgeSent => 'Sent';

  @override
  String get sellerWorkDocStatusFileReady => 'Document ready';

  @override
  String get sellerWorkFlowTemplate => 'From a template';

  @override
  String get sellerWorkFlowScratch => 'From scratch';

  @override
  String get sellerWorkFlowReview => 'Document review';

  @override
  String get sellerWorkDocService => 'Service';

  @override
  String get sellerWorkDocDocument => 'Document';

  @override
  String get sellerWorkDocCreated => 'Created';

  @override
  String get sellerWorkDocNeed => 'Client\'s need';

  @override
  String get sellerWorkDocAnswers => 'Client-filled details';

  @override
  String get sellerWorkDocTemplate => 'Original template';

  @override
  String get sellerWorkDocNoTemplate => 'Template file not found';

  @override
  String get sellerWorkDocClaim => 'Take this case';

  @override
  String get sellerWorkDocClaimedOk => 'You took this case';

  @override
  String get sellerWorkDocClaimedByOther =>
      'Another advocate already took this case.';

  @override
  String get sellerWorkDocClaimError =>
      'Couldn\'t claim this case. Please try again.';

  @override
  String get sellerWorkDocLocked => 'Editor closed';

  @override
  String get sellerWorkDocChooseFile => 'Choose file';

  @override
  String get sellerWorkDocFilePlaceholder => 'No file chosen';

  @override
  String get sellerWorkDocInvalidFileType => 'Please upload a DOCX file only';

  @override
  String get sellerWorkDocFulfillSubmit => 'Send to client';

  @override
  String get sellerWorkDocFulfilled => 'Document sent to the client';

  @override
  String get sellerWorkDocFulfillError =>
      'Couldn\'t send it. Please try again.';

  @override
  String get sellerWorkDocEditorFile => 'Draft file';

  @override
  String get sellerWorkDocSaveDraft => 'Save draft';

  @override
  String sellerWorkDocDraftSavedAt(String time) {
    return 'Saved at $time';
  }

  @override
  String get sellerWorkDocDraftError => 'Couldn\'t save. Please try again.';

  @override
  String get sellerWorkDocFinalize => 'Send to client';

  @override
  String get sellerWorkDocFinalizeConfirmText =>
      'The document will be sent to the client. Continue?';

  @override
  String get sellerWorkDocFinalizeConfirmYes => 'Yes, send it';

  @override
  String get sellerWorkDocFinalizeSent => 'Sent to the client';

  @override
  String get sellerWorkDocFinalizeError =>
      'Couldn\'t finalize. Please try again.';

  @override
  String get sellerWorkDocFinalizeNotesDefault => 'Document prepared';

  @override
  String get sellerWorkDocFinalFile => 'Final document';

  @override
  String get sellerWorkDocNoFinalYet => 'No finalized file yet.';

  @override
  String get sellerWorkDocNeedClaimTitle =>
      'This case hasn\'t been claimed yet';

  @override
  String get sellerWorkDocNeedClaimLead =>
      'Claim the case first to open the editor.';

  @override
  String get sellerWorkDocBlockedTitle => 'The editor did not open';

  @override
  String get sellerWorkDocBlockedFallback =>
      'The editor is closed for this request. No reason was given. Retry, or contact support.';

  @override
  String get sellerWorkDocBlockedNoSystem =>
      'The in-app editor isn\'t supported for this document. Download the file, edit it, and upload the finished version.';

  @override
  String get sellerWorkDocStartMeeting => 'Start meeting';

  @override
  String get sellerWorkDocMeetingHint =>
      'A 15-minute meeting, extendable if you need longer';

  @override
  String get sellerWorkDocMeetingTitle => 'Document meeting';

  @override
  String get sellerWorkDocMeetingError => 'Couldn\'t start the meeting.';

  @override
  String get sellerWorkCasesEmptyTitle => 'No cases yet';

  @override
  String get sellerWorkCasesEmptyText => 'Your cases will appear here.';

  @override
  String get sellerWorkCaseNotFound => 'Case not found';

  @override
  String get sellerWorkCaseStatus => 'Status';

  @override
  String get sellerWorkCaseStage => 'Stage';

  @override
  String get sellerWorkCaseStagePh => 'e.g. Investigation';

  @override
  String get sellerWorkCaseNextAction => 'Next action';

  @override
  String get sellerWorkCaseNextActionPh => 'What happens next';

  @override
  String get sellerWorkCaseSaved => 'Case updated';

  @override
  String get sellerWorkCaseSaveFailed => 'Case not saved';

  @override
  String get sellerWorkCaseReadOnly =>
      'You aren\'t allowed to change this case.';

  @override
  String get sellerWorkFlowEmpty => 'No status changes yet.';

  @override
  String get sellerWorkFlowNextStep => 'Next step';

  @override
  String sellerWorkFlowMoved(String status) {
    return 'Status updated: $status';
  }

  @override
  String get sellerWorkFlowConflict =>
      'This action isn\'t possible now. The status has already changed.';

  @override
  String get sellerWorkFlowForbidden =>
      'You may not change this order\'s status.';

  @override
  String get sellerWorkFlowActionStarted => 'Start work';

  @override
  String get sellerWorkFlowActionInProgress => 'In progress';

  @override
  String get sellerWorkFlowActionResultReady => 'Result ready';

  @override
  String get sellerWorkFlowActionDelivered => 'Deliver to client';

  @override
  String get sellerWorkFlowActionWaitingInfo => 'Request information';

  @override
  String get sellerWorkFlowActionWaitingDocs => 'Request documents';

  @override
  String get sellerWorkErrAssignmentNotAccepting =>
      'This order can\'t be accepted right now.';

  @override
  String get sellerWorkErrAssignmentNotDeclinable =>
      'This order can no longer be declined.';

  @override
  String get sellerWorkErrDeclineReasonRequired =>
      'Choose a reason for declining.';

  @override
  String get sellerWorkErrDeadlineExpired => 'The time to answer is over.';

  @override
  String get sellerWorkErrResultRequired =>
      'To complete, write the result or attach a file.';

  @override
  String get sellerWorkErrChecklistIncomplete =>
      'Required checklist items are not done yet. Complete them or skip them with a reason, then complete the order again.';

  @override
  String get sellerWorkErrUnknownPriceOptions =>
      'One of the selected options is no longer available. The option list was refreshed.';

  @override
  String get sellerWorkErrDuplicatePriceOption =>
      'An option was selected twice. Check your selection.';

  @override
  String get sellerWorkErrNegativePriceAdjustment =>
      'An option can\'t lower the price. The option list was refreshed.';

  @override
  String get sellerWorkErrAdditionalMustIncrease =>
      'A supplemental payment must raise the final price. Pick another option.';

  @override
  String get sellerWorkErrAdditionalNotAllowed =>
      'A supplemental payment can\'t be requested for this order.';

  @override
  String get sellerWorkErrActiveOrderNotFound =>
      'This order isn\'t active right now, so cancellation can\'t be requested. Refresh the page.';

  @override
  String get sellerWorkErrReviewAlreadyOpen =>
      'A cancellation request for this order is already open.';

  @override
  String get sellerWorkErrCallcenterRoleRequired =>
      'This queue is for call-center operators only. Ask an administrator if you need access.';

  @override
  String get sellerWorkAreaCriminal => 'Criminal cases';

  @override
  String get sellerWorkAreaEconomic => 'Economic cases';

  @override
  String get sellerWorkAreaCivil => 'Civil cases';

  @override
  String get sellerWorkAreaFamily => 'Family cases';

  @override
  String get sellerWorkAreaLabor => 'Labor disputes';

  @override
  String get sellerWorkAreaAdministrative => 'Administrative cases';

  @override
  String get sellerWorkAreaTax => 'Tax disputes';

  @override
  String get sellerWorkKindUrgent => 'Urgent';

  @override
  String get sellerWorkKindDocuments => 'Documents';

  @override
  String sellerWorkDueOn(String date) {
    return 'Due $date';
  }

  @override
  String get sellerWorkOverdue => 'Overdue';

  @override
  String sellerWorkOverdueSince(String date) {
    return 'Overdue since $date';
  }

  @override
  String get sellerWorkDeadlinePaused => 'Deadline paused';

  @override
  String get sellerWorkPaidSafe => 'Paid, protected by Tezkor Himoya';

  @override
  String get sellerWorkLeadInProgress =>
      'Complete the checklist and deliver the result to the client.';

  @override
  String get sellerWorkClientRating => 'Client rating';

  @override
  String sellerWorkDeliverLeft(int n) {
    return '$n required checklist items left before completing';
  }

  @override
  String get sellerWorkAcceptConfirmTitle => 'Accept this order?';

  @override
  String get sellerWorkAcceptConfirmText =>
      'The order will be assigned to you and a secure chat with the client will open.';

  @override
  String get sellerWorkAcceptConfirmYes => 'Yes, accept';

  @override
  String get sellerWorkDetailsTitle => 'Details';

  @override
  String get sellerWorkAcceptedText =>
      'The order is yours. You can get started.';

  @override
  String get sellerWorkDeclinedText =>
      'The offer will go to other specialists.';

  @override
  String get sellerWorkOpenRequest => 'Respond';

  @override
  String get sellerWorkUrgentStepDone => 'Done';

  @override
  String get sellerWorkDocDeliveredText =>
      'The document was sent to the client. They can download it in the app.';

  @override
  String get sellerWorkShowLess => 'Show less';

  @override
  String sellerWorkCaseDue(String date) {
    return 'Due $date';
  }

  @override
  String get sellerWorkLiveHeadline => 'Response deadline';

  @override
  String get sellerWorkLiveTitle => 'Respond to the order';

  @override
  String get sellerWorkLiveLeft => 'left';

  @override
  String get sellerWorkLiveAnswered => 'Response sent';

  @override
  String get sellerWorkLiveExpired => 'Response time is over';

  @override
  String get sellerWorkOrdersEmptyTitle => 'No orders yet';

  @override
  String get sellerWorkAiQuestionsTitle => 'Questions for the client · TH AI';

  @override
  String get sellerWorkAiQuestionsSummary =>
      'Suggests what information the work needs';

  @override
  String get sellerWorkAiQuestionsLead =>
      'TH AI prepares clarifying questions for the client about this order.';

  @override
  String get sellerWorkAiQuestionsMake => 'Prepare questions';

  @override
  String get sellerWorkAiQuestionsLoading =>
      'TH AI is preparing questions. This can take up to 20 seconds.';

  @override
  String get sellerWorkAiQuestionsHint =>
      'Tick the ones you need. They go into the chat message field — edit and send them yourself.';

  @override
  String sellerWorkAiQuestionsToChat(int n) {
    return 'Put in chat · $n';
  }

  @override
  String sellerWorkUrgentPanelOthers(String names) {
    return 'Other advocates in the group: $names';
  }

  @override
  String sellerWorkUrgentPanelYou(String name) {
    return '$name (you)';
  }

  @override
  String get sellerWorkPillPriceTurn => 'Reply on price';

  @override
  String get sellerWorkPillTaken => 'Taken by another';

  @override
  String get sellerWorkPillForbidden => 'No access';

  @override
  String get sellerWorkPillRework => 'Rework';

  @override
  String get sellerWorkPillCancelReview => 'Cancellation request';

  @override
  String get sellerWorkPillDocument => 'Document request';

  @override
  String get sellerWorkCompleteNoticeTitle => 'Complete the service?';

  @override
  String get sellerWorkCompleteNoticeText =>
      'The rest of the money is sent after a 15-minute review period. If the client complains during that time, the payout is paused until the issue is resolved.';

  @override
  String get sellerWorkCompleteAmtReleased => 'Already sent for payout';

  @override
  String get sellerWorkCompleteAmtOnCompletion => 'On completion';

  @override
  String get sellerWorkCompleteAmtAfterWindow => 'After 15 minutes';

  @override
  String get sellerWorkCompleteAmtHeld => 'On hold';

  @override
  String get sellerWorkCompleteNoticeConfirm => 'Yes, complete';

  @override
  String get sellerWorkCompleteNoticeKeep => 'Not now';

  @override
  String get sellerWorkV3UrgentPageTitle => 'Urgent request';

  @override
  String get sellerWorkV3CaseTitle => 'Case';

  @override
  String sellerWorkV3CreatedAt(String date) {
    return 'Created: $date';
  }

  @override
  String sellerWorkV3RequestedAt(String date) {
    return 'Requested: $date';
  }

  @override
  String get sellerWorkV3ClientNeed => 'Client\'s request';

  @override
  String get sellerWorkV3UrgentAssigned => 'Assigned to you';

  @override
  String get sellerWorkV3UrgentChatText =>
      'The client is waiting for your reply in the chat';

  @override
  String get sellerWorkV3UrgentScheduled => 'Meeting scheduled';

  @override
  String get sellerWorkV3UrgentActive => 'Consultation in progress';

  @override
  String get sellerWorkV3UrgentDone => 'Consultation finished';

  @override
  String get sellerWorkV3UrgentDetails => 'Request details';

  @override
  String get sellerWorkV3Channel => 'Contact type';

  @override
  String get sellerWorkV3MeetingLength => 'Meeting length';

  @override
  String get sellerWorkV3MeetingNote => 'Meeting note';

  @override
  String get sellerWorkV3ClientPhone => 'Client\'s phone';

  @override
  String get sellerWorkV3History => 'History';

  @override
  String get sellerWorkV3Optional => 'Optional';

  @override
  String get sellerWorkV3Note => 'Note';

  @override
  String get sellerWorkV3Completing => 'Finishing…';

  @override
  String get sellerWorkV3Saving => 'Saving…';

  @override
  String get sellerWorkV3Sending => 'Sending…';

  @override
  String get sellerWorkV3DocNew => 'New request';

  @override
  String get sellerWorkV3DocPrepare => 'Prepare the document';

  @override
  String get sellerWorkV3DocPrepareText =>
      'Download the template, prepare it in Word and send it to the client';

  @override
  String get sellerWorkV3DocLegacyText =>
      'Upload the finished DOCX and send it to the client';

  @override
  String get sellerWorkV3DocSteps => 'Deliver the document';

  @override
  String get sellerWorkV3DocStep1 => 'Download the template';

  @override
  String get sellerWorkV3DocStep1Text =>
      'Open it in Word and fill in the client\'s details';

  @override
  String get sellerWorkV3DocStep2 => 'Choose the finished DOCX';

  @override
  String get sellerWorkV3DocStep2Text => 'Only a .docx file is accepted';

  @override
  String get sellerWorkV3DocStep3 => 'Send it to the client';

  @override
  String get sellerWorkV3DocStep3Text =>
      'The document appears in the client\'s app right away';

  @override
  String get sellerWorkV3DocChangeFile => 'Choose another file';

  @override
  String get sellerWorkV3DocClientData => 'Client\'s details';

  @override
  String get sellerWorkV3DocMeeting => 'Meeting with the client';

  @override
  String get sellerWorkV3DocEditor => 'Document in the editor';

  @override
  String get sellerWorkV3DocEditorWeb => 'Website editor';

  @override
  String get sellerWorkV3DocEditorDraft => 'Text draft';

  @override
  String get sellerWorkV3DocEditorWebText =>
      'If you edited the document in the website editor, send it to the client from here.';

  @override
  String get sellerWorkV3DocEditorDraftText =>
      'You can write the text here and send it to the client.';

  @override
  String get sellerWorkV3Draft => 'Draft';

  @override
  String get sellerWorkV3CaseUpdate => 'Update status and stage';

  @override
  String get sellerWorkV3CaseDetails => 'Case details';

  @override
  String get sellerWorkV3CaseOrder => 'Linked order';

  @override
  String get sellerWorkV3CaseOrderSummary => 'Status history and next step';

  @override
  String sellerWorkV3CaseMoveLead(String status) {
    return 'The order status will change to “$status”.';
  }

  @override
  String get sellerWorkV3NextStep => 'Next step';

  @override
  String get sellerWorkV3CaseType => 'Case type';

  @override
  String get sellerWorkV3UrgentStepRequest => 'Request';

  @override
  String get sellerWorkV3UrgentStepMeeting => 'Time';

  @override
  String get sellerWorkV3UrgentStepWork => 'In progress';

  @override
  String get sellerWorkV3UrgentStepResult => 'Result';

  @override
  String get sellerWorkV3DocStepNew => 'New';

  @override
  String get sellerWorkV3DocStepTaken => 'Taken';

  @override
  String get sellerWorkV3DocStepReady => 'Ready';

  @override
  String get sellerWorkV3DocStepSent => 'Sent';

  @override
  String get sellerWorkV3DocEditorSend => 'Send this document';

  @override
  String get sellerWorkV3CaseTools => 'Hearings, tasks and files';

  @override
  String get sellerWorkV3CaseToolsSummary =>
      'Calendar, tasks and files for this case';

  @override
  String get sellerWorkV3CaseHearingAdd => 'Add a court hearing';

  @override
  String get sellerWorkV3CaseTasks => 'Case tasks';

  @override
  String get settingsHubTitle => 'Settings';

  @override
  String get settingsHubLead =>
      'Account, security and app settings in one place.';

  @override
  String get settingsHubGroupAccount => 'Account';

  @override
  String get settingsHubGroupApp => 'App';

  @override
  String get settingsHubGroupLegal => 'Legal';

  @override
  String get settingsHubPersonalHint => 'Name, phone and email';

  @override
  String get settingsHubOtpHint => 'Choose where your code arrives';

  @override
  String get settingsHubSessionsHint => 'Devices signed in to your account';

  @override
  String get settingsHubNotificationsHint =>
      'Choose which notifications you get';

  @override
  String get settingsHubLegalHint => 'Terms, privacy and consents';

  @override
  String get settingsHubPresence => 'My online status';

  @override
  String get settingsHubPresenceOn =>
      'People you chat with see when you\'re online and your last seen time';

  @override
  String get settingsHubPresenceOff =>
      'Hidden. People only see roughly when you were last here';

  @override
  String get settingsHubPresenceFailed => 'Couldn\'t save. Please try again';

  @override
  String get settingsHubShake => 'Shake to report a bug';

  @override
  String get settingsHubShakeOn =>
      'Shake the phone to report a bug with a screenshot';

  @override
  String get settingsHubShakeOff => 'Off. Shaking the phone does nothing';

  @override
  String get shakeReportTitle => 'Found a bug?';

  @override
  String get shakeReportLead =>
      'We took a screenshot. Mark the problem on it and tell us about it.';

  @override
  String get shakeReportWrite => 'Report the bug';

  @override
  String get shakeReportMark => 'Mark on screenshot';

  @override
  String get shakeReportMarked => 'Marked';

  @override
  String get shakeReportHint =>
      'This window opens when you shake the phone. You can turn it off in Settings.';

  @override
  String get shareTargetTitle => 'Where to save?';

  @override
  String get shareTargetScans => 'To My scans';

  @override
  String get shareTargetFiles => 'To My files';

  @override
  String get shareTargetFilesHint => 'Work files — choose a folder';

  @override
  String get shareTargetChatSeller => 'Send to a client (chat)';

  @override
  String get shareTargetChatClient => 'Send to a chat';

  @override
  String get shareTargetChatHint =>
      'Pick a chat, the file will be ready to send';

  @override
  String get shareIncomingTitle => 'File received';

  @override
  String shareIncomingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count files',
      one: '$count file',
    );
    return '$_temp0';
  }

  @override
  String get shareFolderBar => 'Choose a folder';

  @override
  String get shareUploadHere => 'Upload here';

  @override
  String get shareChatsBar => 'Choose a chat to send the file';

  @override
  String get shareCancel => 'Cancel';

  @override
  String get shareSignInFirst => 'Sign in first to send the file';

  @override
  String get sheetsReopenLabel => 'Comment';

  @override
  String get sheetsReopenHelp =>
      'Optional: tell us what is still unresolved. It helps the operator respond faster.';

  @override
  String get sheetsReopenBusy => 'Reopening…';

  @override
  String get shellHome => 'Home';

  @override
  String get shellChats => 'Messages';

  @override
  String get shellOrders => 'Applications';

  @override
  String get shellProfile => 'Profile';

  @override
  String get shellCabinet => 'Home';

  @override
  String get shellRequests => 'Orders';

  @override
  String get shellServices => 'Services';

  @override
  String get shellAiTab => 'AI';

  @override
  String get sosTitle => 'Emergency help';

  @override
  String get sosLead => 'Tap the button and a duty lawyer will contact you.';

  @override
  String get sosCallNow => 'Call now';

  @override
  String sosCallFailed(String phone) {
    return 'Couldn\'t start the call. Dial the number manually: $phone';
  }

  @override
  String get sosCatLabel => 'Situation type';

  @override
  String get sosCatArrest => 'Detained';

  @override
  String get sosCatPolice => 'Police called';

  @override
  String get sosCatCourt => 'Court process';

  @override
  String get sosCatSearch => 'Search / raid';

  @override
  String get sosCatContract => 'Urgent contract';

  @override
  String get sosCatOther => 'Other';

  @override
  String get sosDescLabel => 'Briefly: what happened?';

  @override
  String get sosDescHint => 'Describe the situation in a line or two…';

  @override
  String get sosConnect => 'Connect to a duty lawyer';

  @override
  String get sosConnectHint =>
      'Tapping the button alerts a duty lawyer immediately.';

  @override
  String get sosConnecting => 'Connecting…';

  @override
  String get sosConnectingSub => 'Finding a duty lawyer';

  @override
  String get sosConnectedTitle => 'Lawyer found';

  @override
  String get sosDutyLawyer => 'Duty lawyer';

  @override
  String get sosDutyRole => 'Duty legal help';

  @override
  String get sosOpenChat => 'Open chat';

  @override
  String get sosSentTitle => 'Request received';

  @override
  String get sosSentSub => 'A duty lawyer will contact you shortly.';

  @override
  String get sosAgain => 'Send again';

  @override
  String get sosFailedTitle => 'Couldn\'t send the request';

  @override
  String get sosFailedHotline =>
      'Don\'t lose time. Call our call center right now.';

  @override
  String get sosUnavailable =>
      'The emergency request service is unavailable right now.';

  @override
  String get sosEdit => 'Edit details';

  @override
  String get sosPlanLockedTitle =>
      'Emergency help comes with the Personal Lawyer plan';

  @override
  String get sosPlanLockedText =>
      'Get the Personal Lawyer plan to use emergency help.';

  @override
  String get sosPlanChooseHint =>
      'Once the plan is active, emergency help opens right here.';

  @override
  String get sosPlanSheetTitle =>
      'This service works for those who bought the Personal Lawyer plan';

  @override
  String get sosPlanSheetText =>
      'Once the plan is active, you can reach the duty lawyer from this page in an emergency.';

  @override
  String get sosPlanBuy => 'Buy the plan';

  @override
  String get sosLimitTitle => 'Your emergency help minutes are used up';

  @override
  String sosLimitResetOn(String date) {
    return 'Your minutes renew on $date.';
  }

  @override
  String get sosLimitResetEvery =>
      'Your minutes renew every 30 days from the start of your plan.';

  @override
  String get sosLimitHotline =>
      'In an emergency, you can get help on our hotline.';

  @override
  String get sosHistoryTitle => 'My requests';

  @override
  String get sosHistoryEmpty => 'No requests yet.';

  @override
  String sosHistoryLawyer(String name) {
    return 'Advocate: $name';
  }

  @override
  String get sosHistoryCancel => 'Cancel';

  @override
  String get sosHistoryCancelTitle => 'Cancel this request?';

  @override
  String get sosHistoryCancelLead =>
      'The on-duty advocate won\'t contact you. You can send a new request if needed.';

  @override
  String get sosHistoryCancelConfirm => 'Yes, cancel it';

  @override
  String get sosHistoryCancelled => 'Request cancelled';

  @override
  String get sosHistoryNotCancellable =>
      'This request is already finished. It can\'t be cancelled.';

  @override
  String get sosHistoryCancelForbidden => 'You can\'t cancel this request.';

  @override
  String get sosStatusRinging => 'Calling an operator';

  @override
  String get sosStatusAssigned => 'Advocate assigned';

  @override
  String get sosStatusOnTheWay => 'Advocate on the way';

  @override
  String get sosStatusArrived => 'Advocate arrived';

  @override
  String get sosStatusInProgress => 'In progress';

  @override
  String get sosStatusDone => 'Completed';

  @override
  String get sosStatusCancelled => 'Cancelled';

  @override
  String get sosStatusClosed => 'Closed';

  @override
  String get sosLiveSearching => 'Finding a lawyer';

  @override
  String get sosLiveTimer => 'Since sent';

  @override
  String get sosLiveBadge => 'Connected';

  @override
  String get sosLiveDone => 'Request completed';

  @override
  String get supportTitle => 'Help center';

  @override
  String get supportNewChat => 'New chat';

  @override
  String get supportActiveSection => 'Active chats';

  @override
  String get supportClosedSection => 'Closed chats';

  @override
  String get supportEmptyTitle => 'You haven\'t chatted with an operator yet';

  @override
  String get supportEmptyText =>
      'If you have a question, message an operator. The reply appears here and in notifications.';

  @override
  String get supportUnavailable =>
      'Support is temporarily unavailable. Please try again a bit later.';

  @override
  String get supportUntitled => 'Operator chat';

  @override
  String supportUnread(int count) {
    return 'Unread messages: $count';
  }

  @override
  String get supportTeamName => 'Tezkor Himoya support';

  @override
  String get supportOperatorSoon => 'An operator will join soon';

  @override
  String get supportReplyFast => 'We usually reply quickly';

  @override
  String get supportWaitingNote =>
      'An operator will join shortly. The reply will appear in this chat.';

  @override
  String get supportUrgent => 'Urgent';

  @override
  String get supportUrgentHint => 'Turn on if it can\'t wait';

  @override
  String supportOpened(String date) {
    return 'Opened: $date';
  }

  @override
  String get supportStatusAiHandling => 'AI is replying';

  @override
  String get supportStatusWaitingOperator => 'Waiting for operator';

  @override
  String get supportStatusClaimed => 'Operator joined';

  @override
  String get supportStatusTransferred => 'Transferred';

  @override
  String get supportStatusWaitingConfirm => 'Awaiting confirmation';

  @override
  String get supportStatusReopened => 'Reopened';

  @override
  String get supportStatusClosed => 'Closed';

  @override
  String get supportStatusResolved => 'Resolved';

  @override
  String get supportStatusCancelled => 'Cancelled';

  @override
  String get supportStatusInProgress => 'In progress';

  @override
  String get supportStatusOpen => 'Open';

  @override
  String get supportStatusNew => 'New';

  @override
  String get supportCategoryGeneral => 'General';

  @override
  String get supportCategorySubscription => 'Plan / subscription';

  @override
  String get supportCategoryPayment => 'Payment';

  @override
  String get supportCategoryMarketplace => 'Finding a lawyer';

  @override
  String get supportCategoryDocuments => 'Documents';

  @override
  String get supportCategoryUrgent => 'Urgent advocate';

  @override
  String get supportCategoryAccount => 'Account';

  @override
  String get supportCategoryTechnical => 'Technical issue';

  @override
  String get supportRoleOperator => 'Operator';

  @override
  String get supportRoleAi => 'AI instructor';

  @override
  String get supportRoleSystem => 'System';

  @override
  String get supportRoleManager => 'Manager';

  @override
  String get supportRoleAdmin => 'Admin';

  @override
  String get supportRoleSales => 'Sales';

  @override
  String get supportNewLead =>
      'Describe the problem. An operator replies in this chat.';

  @override
  String get supportFieldCategory => 'What\'s it about?';

  @override
  String get supportCategoryAuto => 'Detect from my text';

  @override
  String get supportCategoryAutoHint =>
      'If you skip the topic, we\'ll detect it from your text.';

  @override
  String supportCategoryDetected(String topic) {
    return 'Topic detected from your text: $topic';
  }

  @override
  String get supportFieldMessage => 'Briefly describe the problem';

  @override
  String get supportMessageHint =>
      'For example: payment fails when buying a plan';

  @override
  String supportMessageTooShort(int min) {
    return 'Write at least $min characters';
  }

  @override
  String get supportSubmit => 'Start the chat';

  @override
  String supportCreated(String id) {
    return 'Chat started: $id';
  }

  @override
  String get supportCreatedPlain => 'Chat started';

  @override
  String get supportProcessText =>
      'We\'re passing your request to an operator.';

  @override
  String get supportDoneTitle => 'Request sent';

  @override
  String supportDoneText(String id) {
    return 'Request number: $id. The operator\'s reply will appear in this chat.';
  }

  @override
  String get supportDoneTextPlain =>
      'The operator\'s reply will appear in this chat.';

  @override
  String get supportFbProcessText =>
      'We\'re passing your feedback to our team.';

  @override
  String supportFbDoneText(String id) {
    return 'Request number: $id. We\'ll review it and reply.';
  }

  @override
  String get supportFbDoneTextPlain => 'We\'ll review it and reply.';

  @override
  String get supportLoadOlder => 'Earlier messages';

  @override
  String get supportNoMessages => 'No messages yet';

  @override
  String get supportNoMessagesText =>
      'Write your question. An operator will reply in this chat.';

  @override
  String get supportComposerHint => 'Type your message…';

  @override
  String get supportToday => 'Today';

  @override
  String get supportYesterday => 'Yesterday';

  @override
  String get supportClosedTitle => 'Chat closed';

  @override
  String supportClosedAt(String date) {
    return 'Closed: $date';
  }

  @override
  String get supportResolution => 'Resolution';

  @override
  String get supportNoResolution => 'The operator didn\'t leave a summary.';

  @override
  String get supportReopen => 'Reopen';

  @override
  String get supportReopenReason => 'What is still unresolved? (optional)';

  @override
  String get supportReopenHint => 'For example: the payment still fails';

  @override
  String get supportReopenDo => 'Reopen the chat';

  @override
  String get supportReopened =>
      'The chat is open again. You can write to the operator';

  @override
  String get supportReadOnly => 'This chat isn\'t yours. You can only view it.';

  @override
  String get supportMissingTitle => 'Chat not found';

  @override
  String get supportMissingText => 'This chat was deleted or isn\'t yours.';

  @override
  String get supportFileUnavailable => 'This file can\'t be opened in the app.';

  @override
  String get supportLiveHeadline => 'Support';

  @override
  String get supportLiveStepSent => 'Sent';

  @override
  String get supportLiveStepOperator => 'Operator joined';

  @override
  String get supportLiveStepResolved => 'Resolved';

  @override
  String get supportLiveWaiting => 'Waiting for an operator';

  @override
  String get supportLiveWaitingTimer => 'waiting';

  @override
  String get supportLiveAi => 'AI assistant is replying';

  @override
  String get supportLiveClaimed => 'Operator joined';

  @override
  String get supportLiveTransferred => 'Passed to another operator';

  @override
  String get supportLiveReplied => 'Operator replied';

  @override
  String get supportLiveConfirm => 'Confirm the solution';

  @override
  String get supportLiveClosed => 'Request closed';

  @override
  String get supportCallCenter => 'Call center';

  @override
  String get supportHoursOpen => 'Open now';

  @override
  String get supportHoursClosed => 'Closed now';

  @override
  String get supportHoursDayOff => 'Day off today';

  @override
  String supportHoursSchedule(String days, String start, String end) {
    return '$days, $start–$end (Tashkent time)';
  }

  @override
  String get supportDayMon => 'Mon';

  @override
  String get supportDayTue => 'Tue';

  @override
  String get supportDayWed => 'Wed';

  @override
  String get supportDayThu => 'Thu';

  @override
  String get supportDayFri => 'Fri';

  @override
  String get supportDaySat => 'Sat';

  @override
  String get supportDaySun => 'Sun';

  @override
  String get supportCallUs => 'Call';

  @override
  String get supportCallUsFailed =>
      'Couldn\'t start the call. Please dial the number yourself.';

  @override
  String get supportSearchHint => 'Search your chats';

  @override
  String get supportSearchClear => 'Clear search';

  @override
  String get supportSearchEmptyTitle => 'No matching chats';

  @override
  String get supportSearchEmptyText => 'Try another word or clear the search.';

  @override
  String get supportCallIncoming => 'Incoming call';

  @override
  String get supportCallAudio => 'The operator is calling (audio)';

  @override
  String get supportCallVideo => 'The operator is calling (video)';

  @override
  String get supportCallJoin => 'Join';

  @override
  String get supportCallDismiss => 'Close';

  @override
  String get supportCallJoinFailed =>
      'Couldn\'t join the call. Please try again.';

  @override
  String get supportFbTitle => 'Bugs and ideas';

  @override
  String get supportFbHeading => 'Report a bug or suggest an idea';

  @override
  String get supportFbLead =>
      'If something doesn\'t work or you have an idea, write to us. Every request gets a number, and the answer arrives in Support.';

  @override
  String get supportFbKind => 'Request type';

  @override
  String get supportFbKindBug => 'Bug';

  @override
  String get supportFbKindBugSub => 'Something doesn\'t work';

  @override
  String get supportFbKindIdea => 'Suggestion';

  @override
  String get supportFbKindIdeaSub => 'A new idea or improvement';

  @override
  String get supportFbKindOther => 'Other';

  @override
  String get supportFbKindOtherSub => 'A question or opinion';

  @override
  String get supportFbSection => 'Which section?';

  @override
  String get supportFbSubject => 'Short subject';

  @override
  String get supportFbSubjectHint => 'E.g. the payment page won\'t open';

  @override
  String get supportFbDetails => 'Describe in detail';

  @override
  String get supportFbDetailsHint =>
      'What did you do, what did you expect and what happened?';

  @override
  String get supportFbNeedSubject => 'Write a subject (at least 3 characters)';

  @override
  String get supportFbNeedDetails => 'Describe it (at least 10 characters)';

  @override
  String get supportFbShot => 'Screenshot (optional)';

  @override
  String get supportFbShotPick => 'Attach an image';

  @override
  String get supportFbShotHint =>
      'Pick from your gallery. The image is compressed.';

  @override
  String get supportFbShotChoose => 'Choose';

  @override
  String get supportFbShotRemove => 'Remove';

  @override
  String get supportFbShotBadType =>
      'Couldn\'t open this image. Pick another one.';

  @override
  String get supportFbShotTooBig => 'The image is too large (over 20 MB).';

  @override
  String get supportFbNotify => 'Notify me when the answer is ready';

  @override
  String get supportFbEta => 'We usually reply within 1 business day.';

  @override
  String get supportFbSend => 'Send';

  @override
  String get supportFbClear => 'Clear';

  @override
  String supportFbSent(String id) {
    return 'Your request was sent: $id';
  }

  @override
  String get supportFbSentPlain => 'Your request was sent';

  @override
  String get supportFbList => 'Sent requests';

  @override
  String get supportFbListEmpty => 'You haven\'t sent any requests yet';

  @override
  String get supportFbListEmptyText =>
      'Once sent, the status and answer appear here.';

  @override
  String get supportFbListError => 'Couldn\'t load your requests';

  @override
  String get supportFbInReview => 'In review';

  @override
  String get supportFbResolved => 'Resolved';

  @override
  String get supportFbTipsTitle => 'How to write a good request';

  @override
  String get supportFbTip1 =>
      'Say which page you were on and which button you pressed.';

  @override
  String get supportFbTip2 =>
      'Separate what you expected from what actually happened.';

  @override
  String get supportFbTip3 =>
      'Attach a screenshot if you can. That helps us fix it faster.';

  @override
  String get supportFbModDashboard => 'Home';

  @override
  String get supportFbModSos => 'Emergency help';

  @override
  String get supportFbModUrgent => 'Duty lawyer';

  @override
  String get supportFbModUrgentSeller => 'Urgent requests';

  @override
  String get supportFbModServices => 'Services';

  @override
  String get supportFbModServicesSeller => 'My services';

  @override
  String get supportFbModLawyers => 'Specialists';

  @override
  String get supportFbModAi => 'TH AI';

  @override
  String get supportFbModWorks => 'My cases';

  @override
  String get supportFbModOrders => 'Orders';

  @override
  String get supportFbModDocRequests => 'My legal documents';

  @override
  String get supportFbModDocRequestsSeller => 'Document requests';

  @override
  String get supportFbModMessages => 'Messages';

  @override
  String get supportFbModPlans => 'Plans';

  @override
  String get supportFbModSupport => 'Support';

  @override
  String get supportFbModProfile => 'Profile';

  @override
  String get supportFbModNewOrders => 'New orders';

  @override
  String get supportFbModCases => 'My cases';

  @override
  String get supportFbModClients => 'Clients';

  @override
  String get supportFbModCalendar => 'Calendar';

  @override
  String get supportFbModTasks => 'Tasks';

  @override
  String get supportFbModFiles => 'Files';

  @override
  String get supportFbModOrganization => 'Organization';

  @override
  String get supportFbModDocuments => 'Documents';

  @override
  String get supportFbModMeetings => 'Meetings';

  @override
  String get supportFbModReferrals => 'Referrals';

  @override
  String get supportHelpTooltip => 'Help';

  @override
  String get supportHelpTitle => 'Need help?';

  @override
  String get supportHelpLead =>
      'An operator will answer your question about this page.';

  @override
  String get supportHelpOperator => 'Contact an operator';

  @override
  String get supportHelpFeedback => 'Report a bug or an idea';

  @override
  String get tasksTitle => 'My tasks';

  @override
  String get tasksAdd => 'Add task';

  @override
  String get tasksFilterToday => 'Today';

  @override
  String get tasksStageTodo => 'To do';

  @override
  String get tasksStageDoing => 'In progress';

  @override
  String get tasksStageReview => 'In review';

  @override
  String get tasksStageDone => 'Done';

  @override
  String get tasksSearchHint => 'Task, case or description';

  @override
  String get tasksOnlyOpen => 'Unfinished only';

  @override
  String get tasksEmptyTitle => 'No tasks';

  @override
  String get tasksEmptyText => 'New tasks will appear here.';

  @override
  String get tasksEmptyToday => 'Nothing due today';

  @override
  String get tasksEmptyTodo => 'Nothing to do';

  @override
  String get tasksEmptyDoing => 'Nothing in progress';

  @override
  String get tasksEmptyReview => 'Nothing in review';

  @override
  String get tasksEmptyDone => 'No finished tasks yet';

  @override
  String get tasksPriorityHigh => 'High';

  @override
  String get tasksPriorityMedium => 'Medium';

  @override
  String get tasksPriorityLow => 'Low';

  @override
  String get tasksPriorityHighTag => 'High priority';

  @override
  String get tasksPriorityMediumTag => 'Medium priority';

  @override
  String get tasksPriorityLowTag => 'Low priority';

  @override
  String tasksDue(String date) {
    return 'Due $date';
  }

  @override
  String get tasksDueToday => 'Due today';

  @override
  String tasksOverdue(String date) {
    return 'Overdue · $date';
  }

  @override
  String tasksChecklistCount(int done, int total) {
    return 'Checklist $done/$total';
  }

  @override
  String get tasksBlocked => 'Blocked';

  @override
  String get tasksBlockedHint => 'Waiting on someone or something';

  @override
  String get tasksActionStart => 'Start';

  @override
  String get tasksActionToReview => 'Send to review';

  @override
  String get tasksActionDone => 'Mark done';

  @override
  String tasksActionBack(String stage) {
    return 'Move back to “$stage”';
  }

  @override
  String get tasksActionBlock => 'Block';

  @override
  String get tasksActionUnblock => 'Unblock';

  @override
  String get tasksMore => 'More actions';

  @override
  String get tasksDeleteTitle => 'Delete the task?';

  @override
  String tasksDeleteText(String title) {
    return 'The task “$title” will be deleted.';
  }

  @override
  String get tasksDeleted => 'Task deleted';

  @override
  String get tasksDeleteFailed => 'Task not deleted';

  @override
  String get tasksMoveFailed => 'Task status not changed';

  @override
  String get tasksCheckFailed => 'The item was not updated';

  @override
  String get tasksForbidden => 'You are not allowed to change these tasks.';

  @override
  String get tasksReadOnlyTitle => 'View only';

  @override
  String tasksCaseFilter(String title) {
    return 'Case: $title';
  }

  @override
  String get tasksCaseFilterOff => 'All tasks';

  @override
  String get tasksCaseSelected => 'Selected case';

  @override
  String get tasksFormNew => 'New task';

  @override
  String get tasksFormEdit => 'Edit task';

  @override
  String get tasksGroupTask => 'Task';

  @override
  String get tasksGroupCase => 'Case';

  @override
  String get tasksGroupDetails => 'Description';

  @override
  String get tasksGroupChecklist => 'Checklist';

  @override
  String get tasksFieldTitle => 'Title';

  @override
  String get tasksFieldTitleHint => 'What needs to be done';

  @override
  String get tasksFieldPriority => 'Priority';

  @override
  String get tasksFieldDue => 'Due date';

  @override
  String get tasksDueNone => 'Not set';

  @override
  String get tasksFieldCase => 'Case name';

  @override
  String get tasksFieldCaseHint => 'Which case it belongs to (optional)';

  @override
  String get tasksCasePick => 'Choose from my cases';

  @override
  String get tasksCaseSheet => 'Choose a case';

  @override
  String get tasksCaseLinked => 'From my cases';

  @override
  String get tasksCaseUnlink => 'Unlink the case';

  @override
  String get tasksCasesFailed => 'Could not load your cases';

  @override
  String get tasksFieldDescriptionHint => 'More details';

  @override
  String get tasksChecklistHint => 'Item text';

  @override
  String get tasksChecklistAdd => 'Add an item';

  @override
  String get tasksChecklistRemove => 'Remove the item';

  @override
  String get tasksChecklistDone => 'Done';

  @override
  String get tasksCreated => 'Task added';

  @override
  String get tasksSaved => 'Task saved';

  @override
  String get tasksErrTitle => 'Enter the task title';

  @override
  String get tasksDetailTitle => 'Task';

  @override
  String tasksCreatedAt(String date) {
    return 'Created $date';
  }

  @override
  String tasksUpdatedAt(String date) {
    return 'Updated $date';
  }

  @override
  String get tasksOpenCase => 'Open the case';

  @override
  String tasksMovedTo(String stage) {
    return 'Moved to “$stage”';
  }

  @override
  String get tasksFilterAll => 'All';

  @override
  String get tasksFormNewLead => 'Write what needs to be done and by when.';

  @override
  String get tasksDueTomorrow => 'Tomorrow';

  @override
  String get tasksDueIn3Days => 'In 3 days';

  @override
  String get tasksDueInWeek => 'In a week';

  @override
  String get tasksDueNoDate => 'No due date';

  @override
  String get tasksDueOther => 'Another date';

  @override
  String get tasksChecklistCaption => 'Split a big job into small items.';

  @override
  String get tasksEmptyLead =>
      'Add your first task. All your work stays in order here.';

  @override
  String get tasksEmptyHow => 'How does it work?';

  @override
  String get tasksCaseScope => 'Tasks of this case';

  @override
  String tasksStageTrack(String stage) {
    return 'Task stage: $stage';
  }

  @override
  String get tasksFieldClient => 'Client';

  @override
  String get tasksClientPick => 'Choose a client';

  @override
  String get tasksClientSheet => 'Choose a client';

  @override
  String get tasksClientUnnamed => 'Unnamed client';

  @override
  String get tasksClientClear => 'Remove client';

  @override
  String get tasksFilterOverdue => 'Overdue';

  @override
  String get tasksEmptyOverdue => 'No overdue tasks. Everything is on time!';

  @override
  String get tasksDueTodayShort => 'Today';

  @override
  String get tasksDueTomorrowShort => 'Tomorrow';

  @override
  String get tasksTimeOverdue => 'Overdue';

  @override
  String get tasksTimeToday => 'Today';

  @override
  String get tasksTimeWeek => 'This week';

  @override
  String get tasksTimeLater => 'Later';

  @override
  String get tasksTimeNoDue => 'No due date';

  @override
  String get tasksNewTask => 'New task';

  @override
  String get tasksClientScope => 'This client\'s tasks';

  @override
  String get tasksPriorityHighHint => 'Do it first';

  @override
  String get tasksPriorityMediumHint => 'In the usual order';

  @override
  String get tasksPriorityLowHint => 'When there is time';

  @override
  String get tasksIntroHelp => 'How tasks work';

  @override
  String get tasksIntroTitle => 'This is your work notebook';

  @override
  String get tasksIntroText =>
      'Here you write down what needs to be done on each case. Let me show you around.';

  @override
  String get tasksIntroGives => 'What you get:';

  @override
  String get tasksIntroMemoryTitle => 'Nothing slips your mind';

  @override
  String get tasksIntroMemoryText =>
      'Collecting documents, calls and court preparation live in one place.';

  @override
  String get tasksIntroDeadlineTitle => 'Deadlines in plain sight';

  @override
  String get tasksIntroDeadlineText =>
      'An overdue task turns red and moves to the top of the list.';

  @override
  String get tasksIntroCaseTitle => 'Every case in order';

  @override
  String get tasksIntroCaseText =>
      'Link a task to a case. The case page then opens its tasks.';

  @override
  String get tasksIntroStagesTitle => 'Four stages';

  @override
  String get tasksIntroStagesText =>
      'To do, In progress, In review and Done. One button moves a task to the next stage.';

  @override
  String get tasksIntroStart => 'Show me';

  @override
  String get tasksIntroNext => 'Next';

  @override
  String get tasksIntroDone => 'Got it';

  @override
  String get tasksIntroStepAdd =>
      'Add a new task with this button. Give it a title, a due date and a priority. You can link it to a case and split it into items.';

  @override
  String get tasksIntroStepStages =>
      'Every task goes through four stages: To do, In progress, In review and Done. “Today” holds today\'s and overdue tasks.';

  @override
  String get tasksIntroStepMove =>
      'This button moves the task to the next stage. Use the three dots on the card to move it back, put it on hold or edit it.';

  @override
  String get tasksIntroStepHelp =>
      'Open this guide again any time with this button.';

  @override
  String get transcriptQueued => 'In queue';

  @override
  String get transcriptProcessing => 'Converting';

  @override
  String get transcriptLongNote =>
      'Long recordings may take several minutes. You can close the app. We will notify you.';

  @override
  String get transcriptMachineNote =>
      'Machine-generated text. It may contain errors.';

  @override
  String get transcriptNoSpeech => 'No speech detected.';

  @override
  String get transcriptErrUnreadable =>
      'The recording is damaged or its format is not supported.';

  @override
  String get transcriptErrTooLong =>
      'The recording is too long. Recordings up to 4 hours can be converted.';

  @override
  String get transcriptErrMissing => 'The recording is no longer available.';

  @override
  String get transcriptErrStale => 'Conversion took too long. Try again.';

  @override
  String get transcriptErrBusy => 'The service is busy. Try again later.';

  @override
  String get transcriptErrFailed => 'Conversion failed. Try again.';

  @override
  String get transcriptFailedTitle => 'Conversion failed';

  @override
  String get transcriptCallTitle => 'Call transcript';

  @override
  String get transcriptCallAction => 'Convert to text';

  @override
  String get transcriptCallIntroTitle => 'Convert the call recording to text';

  @override
  String get transcriptCallIntroText =>
      'Tezkor Himoya prepares the text. The client does not see it.';

  @override
  String get transcriptErrInProgress =>
      'You can convert it once the recording stops.';

  @override
  String get transcriptBlockInProgressTitle => 'The recording is still running';

  @override
  String get transcriptErrNotStored => 'Check again in a little while.';

  @override
  String get transcriptBlockNotStoredTitle =>
      'The recording is still being sent';

  @override
  String get transcriptErrForbidden =>
      'Call transcripts are available only to advocates and lawyers.';

  @override
  String get transcriptErrNotParticipant =>
      'You are not a participant of this call.';

  @override
  String get transcriptBlockDeniedTitle => 'No access';

  @override
  String get transcriptErrCallNotFound => 'Call not found.';

  @override
  String get transcriptBlockNotFoundTitle => 'Call not found';

  @override
  String get transcriptRecheck => 'Check again';

  @override
  String get transcriptCopy => 'Copy';

  @override
  String get transcriptCopied => 'Text copied';

  @override
  String get transcriptShare => 'Share';

  @override
  String get transcriptLangNameUz => 'Uzbek';

  @override
  String get transcriptLangNameUzCyrl => 'Uzbek (Cyrillic)';

  @override
  String get transcriptLangNameRu => 'Russian';

  @override
  String transcriptSegmentA11y(String time, String text) {
    return '$time: $text';
  }

  @override
  String get urgentTitle => 'Urgent duty lawyer';

  @override
  String get urgentHeroTitle => 'An on-duty advocate, always within reach';

  @override
  String get urgentMetaMinutes => 'Meeting';

  @override
  String get urgentMetaFree => 'Free extension';

  @override
  String urgentMinutesN(int n) {
    return '$n min';
  }

  @override
  String get urgentServicesTitle => 'Choose a service';

  @override
  String get urgentMine => 'My requests';

  @override
  String get urgentKindVideo => 'Video consultation with an advocate';

  @override
  String get urgentKindExpress => 'Urgent legal advice by video call';

  @override
  String get urgentKindDebt => 'Debt recovery';

  @override
  String get urgentKindCyber => 'Help after a cyberattack';

  @override
  String get urgentKindTraffic => 'Road-accident consultation';

  @override
  String get urgentKindChat => 'Consultation over chat';

  @override
  String get urgentKindSecondSingle => 'Second opinion — one advocate';

  @override
  String get urgentKindSecondGroup => 'Second opinion — panel of advocates';

  @override
  String get urgentKindLegacy => 'Urgent consultation';

  @override
  String get urgentGroupSecondOpinion => 'Second opinion';

  @override
  String get urgentGroupVideo => 'Video consultation with an advocate';

  @override
  String get urgentChVideo => 'Video';

  @override
  String get urgentChChat => 'Chat';

  @override
  String get urgentChAudio => 'Audio';

  @override
  String get urgentDeliveryPool =>
      'Your request joins the queue. A free duty advocate takes it.';

  @override
  String get urgentFormLead => 'Your request goes to a free advocate on duty.';

  @override
  String get urgentChannel => 'Format';

  @override
  String get urgentLawyerCount => 'Advocates';

  @override
  String urgentLawyerRange(int min, int max) {
    return '$min to $max';
  }

  @override
  String get urgentLess => 'Fewer';

  @override
  String get urgentMore => 'More';

  @override
  String get urgentNeedPh => 'What happened and what help do you need?';

  @override
  String urgentMissNeed(int n) {
    return 'Describe the problem in at least $n characters';
  }

  @override
  String get urgentMeetingLen => 'Meeting length';

  @override
  String get urgentNextGroup =>
      'We pick advocates who suit your case. Once the meeting time is set, we\'ll let you know.';

  @override
  String get urgentOnDuty =>
      'If a duty advocate is free, you\'re connected right away.';

  @override
  String get urgentFilesInChat =>
      'Files and voice notes are sent in the chat once an advocate takes the request.';

  @override
  String get urgentTotal => 'Total';

  @override
  String get urgentSubmit => 'Send request';

  @override
  String get urgentSent => 'Request sent';

  @override
  String get urgentCtaSingleOpinion => 'Get a single advocate\'s opinion';

  @override
  String get urgentBrowseServices => 'Browse services';

  @override
  String get urgentMissPick => 'Choose a service first';

  @override
  String get urgentMineEmpty => 'No requests';

  @override
  String get urgentMineEmptyText =>
      'Pick a service and send your first request.';

  @override
  String get urgentByOperator => 'Created by operator';

  @override
  String get urgentCallCalling => 'Ringing';

  @override
  String get urgentCallActive => 'Call in progress';

  @override
  String get urgentCallEnded => 'Call ended';

  @override
  String get urgentOpenChat => 'Open chat';

  @override
  String get urgentJoinMeeting => 'Join the meeting';

  @override
  String get urgentStatusOpenPool => 'In the pool';

  @override
  String get urgentStatusClaimed => 'Claimed';

  @override
  String get urgentStatusScheduled => 'Scheduled';

  @override
  String get urgentStatusInProgress => 'In progress';

  @override
  String get urgentStatusMeetingActive => 'Meeting live';

  @override
  String get urgentStatusCompleted => 'Completed';

  @override
  String get urgentStatusCancelled => 'Cancelled';

  @override
  String get urgentStatusExpired => 'Expired';

  @override
  String get urgentResultTitle => 'Result';

  @override
  String get urgentNextAction => 'Next step';

  @override
  String get urgentCancelledTitle => 'Cancelled';

  @override
  String get urgentAttachments => 'Attachments';

  @override
  String get urgentVoiceMessage => 'Voice message';

  @override
  String get urgentCancelRequest => 'Cancel this request';

  @override
  String get urgentCancelConfirm => 'Yes, cancel it';

  @override
  String get urgentCancelDefaultReason => 'Cancelled by the client';

  @override
  String urgentLawyersN(int n) {
    return 'Advocates: $n';
  }

  @override
  String get urgentPrice => 'Price';

  @override
  String get urgentRateTitle => 'Rate the work';

  @override
  String get urgentRateLead =>
      'You can leave a rating for 15 minutes after it is completed.';

  @override
  String urgentRateLeft(String time) {
    return '$time left';
  }

  @override
  String urgentRateStar(int n) {
    return '$n stars';
  }

  @override
  String get urgentRateW1 => 'Poor';

  @override
  String get urgentRateW2 => 'Fair';

  @override
  String get urgentRateW3 => 'Good';

  @override
  String get urgentRateW4 => 'Very good';

  @override
  String get urgentRateW5 => 'Excellent';

  @override
  String get urgentRateLowTitle => 'What went wrong?';

  @override
  String get urgentRateLowPh => 'What went wrong? Write briefly.';

  @override
  String get urgentRateLowHint =>
      'At this rating the complaint goes to the call centre and an operator reviews it.';

  @override
  String get urgentRateSubmit => 'Send the rating';

  @override
  String get urgentRateThanks => 'Thank you for the rating';

  @override
  String urgentRateGiven(int n) {
    return 'You gave $n';
  }

  @override
  String get urgentRateClosedTitle => 'The rating window has closed';

  @override
  String get urgentRateClosedText =>
      'The 15 minutes for rating have passed. This work can no longer be rated.';

  @override
  String get urgentRateCommentHint => 'Your thoughts on the advocate';

  @override
  String get urgentReqTitle => 'Request';

  @override
  String urgentReqSentAt(String date) {
    return 'Sent: $date';
  }

  @override
  String get urgentReqWaitTime => 'Waiting time';

  @override
  String get urgentReqDetails => 'Request details';

  @override
  String get urgentReqAudioCall => 'Audio call';

  @override
  String get urgentReqMeetingAt => 'Meeting time';

  @override
  String get urgentReqHistory => 'Request history';

  @override
  String get urgentReqV3SearchingCall =>
      'The advocate will call you as soon as they are free';

  @override
  String get urgentReqV3SearchingQueue =>
      'We\'ll let you know as soon as a free on-duty advocate takes it';

  @override
  String get urgentCancelTitle => 'Cancel the request?';

  @override
  String get urgentCancelLead =>
      'The request will be closed. You can send a new one any time.';

  @override
  String get urgentCancelReason => 'Reason';

  @override
  String get urgentCancelHint =>
      'If you no longer need help, you can cancel the request.';

  @override
  String get urgentCancelNotAllowed =>
      'This request can no longer be cancelled.';

  @override
  String urgentCancelReasonLine(String reason) {
    return 'Reason: $reason';
  }

  @override
  String get urgentComplaintSent =>
      'Your complaint was sent to the call centre';

  @override
  String get urgentCallFailed =>
      'Couldn\'t connect the call. Your request was created. You can follow it here.';

  @override
  String urgentPriceFrom(String price) {
    return 'from $price';
  }

  @override
  String get urgentActiveTitle => 'Active requests';

  @override
  String get urgentSeeAll => 'See all';

  @override
  String get urgentHowTitle => 'How it works';

  @override
  String get urgentNewRequest => 'New request';

  @override
  String get urgentChatWritten => 'In writing';

  @override
  String get urgentModeQueue => 'Via queue';

  @override
  String get urgentStepSent => 'Sent';

  @override
  String get urgentStepAccepted => 'Accepted';

  @override
  String get urgentStepConsult => 'Consultation';

  @override
  String get urgentStepDone => 'Done';

  @override
  String get urgentHeadOpenPool => 'Finding an advocate';

  @override
  String get urgentHintBackToPool =>
      'Your request is back in the queue. We\'ll let you know as soon as a free on-duty advocate takes it.';

  @override
  String get urgentHeadCallCancelled => 'Call cancelled';

  @override
  String get urgentHeadUnanswered => 'The advocate didn\'t answer';

  @override
  String get urgentHeadClaimed => 'An advocate took your request';

  @override
  String get urgentHintClaimed => 'Your advocate will contact you shortly.';

  @override
  String get urgentHeadScheduled => 'Meeting scheduled';

  @override
  String urgentHintScheduled(String when) {
    return 'Meeting time: $when';
  }

  @override
  String get urgentHeadInProgress => 'Your advocate is on it';

  @override
  String get urgentHintInProgress =>
      'Updates will appear here and in the chat.';

  @override
  String get urgentHeadMeeting => 'Your meeting has started';

  @override
  String get urgentHintMeeting => 'Your advocate is waiting. Join now.';

  @override
  String get urgentHeadCompleted => 'Request completed';

  @override
  String get urgentHeadCancelled => 'Request cancelled';

  @override
  String get urgentHintCancelled => 'You can send a new request any time.';

  @override
  String get urgentHeadExpired => 'Request expired';

  @override
  String get urgentHintExpired =>
      'No one took your request in time. Please send a new one.';

  @override
  String get urgentOnDutyLawyer => 'On-duty advocate';

  @override
  String get urgentYourRequest => 'Your request';

  @override
  String get urgentLiveHeadline => 'Urgent lawyer';

  @override
  String get urgentLiveSearching => 'Finding an advocate';

  @override
  String get urgentLiveQueued => 'Waiting for an on-duty advocate';

  @override
  String get urgentLiveWaiting => 'waiting';

  @override
  String get urgentLiveAssigned => 'Advocate assigned';

  @override
  String urgentLiveContactSoon(String name) {
    return '$name will contact you shortly';
  }

  @override
  String get urgentLiveScheduled => 'Meeting scheduled';

  @override
  String urgentLiveScheduledAt(String time) {
    return 'Meeting at $time';
  }

  @override
  String get urgentLiveLeft => 'left';

  @override
  String get urgentLiveInProgress => 'Consultation in progress';

  @override
  String get urgentLiveDone => 'Consultation completed';

  @override
  String get urgentLiveRateHint => 'Don\'t forget to rate your advocate';

  @override
  String get urgentLiveCancelled => 'Request cancelled';

  @override
  String get urgentLiveExpired => 'Request expired';

  @override
  String get urgentLiveTimeCame => 'It\'s time for your meeting';

  @override
  String get urgentLiveEnter => 'Join';

  @override
  String urgentLiveSoon(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Your meeting starts in $minutes minutes',
      one: 'Your meeting starts in $minutes minute',
    );
    return '$_temp0';
  }

  @override
  String urgentLiveRateBy(String time) {
    return 'Rate your advocate by $time';
  }

  @override
  String get urgentDutyMark => 'Duty lawyer';

  @override
  String get urgentTrackRequest => 'Request';

  @override
  String get urgentTrackLawyer => 'Advocate';

  @override
  String get urgentTrackWork => 'In progress';

  @override
  String get urgentTrackResult => 'Result';

  @override
  String get urgentCardLawyers => 'Advocates';

  @override
  String get urgentFilterAll => 'All';

  @override
  String get urgentFilterActive => 'Active';

  @override
  String get urgentFilterDone => 'Completed';

  @override
  String urgentListRate(String time) {
    return 'Rate · $time left';
  }

  @override
  String get urgentListDone => 'Completed';

  @override
  String get urgentListRated => 'Rated';

  @override
  String get urgentListCancelled => 'Cancelled';

  @override
  String get urgentListExpired => 'Expired';

  @override
  String get urgentListEmptyTab => 'No requests in this section';

  @override
  String get urgentLandingBadge => '24/7';

  @override
  String get urgentLandingBannerTitle => 'An advocate helps you any time';

  @override
  String get urgentLandingBannerText => 'Reach them by video, call or chat.';

  @override
  String get urgentLandingNoServices => 'No services yet';

  @override
  String get urgentKindMetaChat => 'in writing';

  @override
  String get urgentKindAudioNote =>
      'Choose an audio or video call below. With video, your camera turns on once the advocate answers.';

  @override
  String get urgentSituationDirHint => 'You can pick several';

  @override
  String urgentSituationHelper(int n) {
    return 'At least $n characters. You\'ll send files to the advocate in the chat.';
  }

  @override
  String get urgentKindGroupLock =>
      'The panel is open to clients who have already used a service through Tezkor Himoya.';

  @override
  String get urgentServiceLeadExpress =>
      'You\'re connected to a free duty advocate right away';

  @override
  String get urgentServiceLeadTraffic =>
      'Talk to an advocate about your road accident';

  @override
  String get urgentServiceLeadVideo =>
      'An advocate advises you in a video meeting';

  @override
  String get urgentServiceLeadChat => 'Get advice from an advocate in a chat';

  @override
  String get urgentServiceLeadSingle =>
      'Another advocate gives an independent view of your case';

  @override
  String get urgentServiceLeadGroup =>
      'Several advocates review your case together';

  @override
  String get urgentServiceTerms => 'Price and terms';

  @override
  String get urgentServicePerLawyer => 'Per advocate';

  @override
  String urgentServiceFreeOnce(String minutes) {
    return '$minutes, once';
  }

  @override
  String get urgentServiceNextMinute => 'Each extra minute';

  @override
  String get urgentServiceHow => 'How you connect';

  @override
  String get urgentServiceHowCall => 'Audio or video call';

  @override
  String get urgentServiceHowVideo => 'Via the queue · video meeting';

  @override
  String get urgentServiceHowChat => 'In writing · secure chat';

  @override
  String get urgentServiceHowChoice => 'Via the queue · video or chat';

  @override
  String get urgentServiceHowGroup => 'We set the meeting time';

  @override
  String get urgentServiceQueuedCall =>
      'If all are busy, your request joins the queue and an advocate calls you back.';

  @override
  String urgentServiceVideoMeeting(String duration) {
    return 'The video meeting lasts $duration.';
  }

  @override
  String get urgentServiceChatHow =>
      'You write to the advocate in a secure chat. No meeting needed.';

  @override
  String urgentServiceChoiceHow(String duration) {
    return 'Choose video or chat below. A video meeting lasts $duration.';
  }

  @override
  String get urgentServiceDescribe => 'Briefly describe the situation';

  @override
  String get urgentServiceConnect => 'Connect to the duty advocate';

  @override
  String get urgentCallAudio => 'Audio call';

  @override
  String get urgentCallVideo => 'Video call';

  @override
  String get urgentCallAudioShort => 'Audio';

  @override
  String get urgentCallVideoShort => 'Video';

  @override
  String get urgentConnectChat => 'Write in chat';

  @override
  String get urgentAreaTitle => 'Which area does the problem concern?';

  @override
  String get urgentAreaHint =>
      'Pick one area. If you are not sure, choose “Not sure” and an operator will sort it out.';

  @override
  String get urgentAreaMiss => 'Choose an area';

  @override
  String get urgentAreaCriminal => 'Criminal cases';

  @override
  String get urgentAreaCivil => 'Civil cases';

  @override
  String get urgentAreaFamily => 'Family cases';

  @override
  String get urgentAreaLabor => 'Labor disputes';

  @override
  String get urgentAreaAdministrative => 'Administrative cases';

  @override
  String get urgentAreaEconomic => 'Economic cases';

  @override
  String get urgentAreaTax => 'Tax disputes';

  @override
  String get urgentAreaRow => 'Area';

  @override
  String get urgentAreaBusiness => 'Business and economic cases';

  @override
  String get urgentAreaTaxCustoms => 'Tax and customs';

  @override
  String get urgentAreaTraffic => 'Road accidents and traffic';

  @override
  String get urgentAreaProperty => 'Real estate and land';

  @override
  String get urgentAreaUnknown => 'Not sure';

  @override
  String get urgentAreaSub => 'What exactly?';

  @override
  String get urgentAreaSubPick => 'Choose';

  @override
  String get urgentAreaSubMiss => 'Choose a topic or “Not sure”';

  @override
  String get urgentAreaStale =>
      'The list of topics was updated. Please choose again.';

  @override
  String get urgentAreaLoadFailed => 'Couldn\'t load the topics';

  @override
  String get urgentAreaClassifying => 'an operator will specify';

  @override
  String get urgentTrafficTopic => 'What happened?';

  @override
  String get urgentTrafficTopicHint =>
      'Choose the option closest to your situation.';

  @override
  String get urgentNoDutyLawyer =>
      'No duty lawyer is available for this topic right now. Please try again a little later.';

  @override
  String get urgentGateTitle =>
      'The advocate panel is for clients who have used a service before';

  @override
  String get urgentGateText =>
      'The panel unlocks after any advocate or lawyer service through Tezkor Himoya.';

  @override
  String get urgentGateSingle => 'For now you can get one advocate\'s opinion.';

  @override
  String get urgentDirectionsJinoiyHibsgaOlish => 'Detention and arrest';

  @override
  String get urgentDirectionsJinoiySurishtiruvTergov =>
      'Inquiry and investigation';

  @override
  String get urgentDirectionsJinoiyEhtiyotChorasi =>
      'Preventive measure (bail, house arrest)';

  @override
  String get urgentDirectionsJinoiySudJarayoni => 'Trial and sentence';

  @override
  String get urgentDirectionsJinoiyJabrlanuvchi => 'Victim\'s rights';

  @override
  String get urgentDirectionsJinoiyShaxsgaQarshi => 'Assault, injury, threats';

  @override
  String get urgentDirectionsJinoiyOgirlikFiribgarlik =>
      'Theft, robbery, fraud';

  @override
  String get urgentDirectionsJinoiyIqtisodiyMansab =>
      'Economic and official crimes';

  @override
  String get urgentDirectionsJinoiyGiyohvandlik => 'Narcotic drugs';

  @override
  String get urgentDirectionsJinoiyKiberjinoyat =>
      'Cybercrime and online scams';

  @override
  String get urgentDirectionsJinoiyVoyagaYetmaganlar => 'Juvenile cases';

  @override
  String get urgentDirectionsJinoiyApellyatsiyaJazo =>
      'Appeal, release from punishment';

  @override
  String get urgentDirectionsMamuriyQamoqJarima =>
      'Administrative arrest and fine';

  @override
  String get urgentDirectionsMamuriyProtokolShikoyat =>
      'Appealing a report or decision';

  @override
  String get urgentDirectionsMamuriyJamoatTartibi => 'Breach of public order';

  @override
  String get urgentDirectionsMamuriyXodimHarakati =>
      'Complaint about police officers';

  @override
  String get urgentDirectionsMamuriyDavlatOrganiSud =>
      'Challenging a state body\'s decision in court';

  @override
  String get urgentDirectionsMamuriyRuxsatnomaLitsenziya =>
      'Permits and licences';

  @override
  String get urgentDirectionsMamuriyMigratsiya =>
      'Migration and foreigners (deportation)';

  @override
  String get urgentDirectionsMamuriyMajburiyIjro => 'Enforcement and recovery';

  @override
  String get urgentDirectionsMamuriyQurilishObodonlashtirish =>
      'Building and landscaping rules';

  @override
  String get urgentDirectionsFuqarolikShartnoma =>
      'Breach of contract and obligations';

  @override
  String get urgentDirectionsFuqarolikQarz => 'Debts and unreturned money';

  @override
  String get urgentDirectionsFuqarolikMeros => 'Inheritance';

  @override
  String get urgentDirectionsFuqarolikZararTovon => 'Damage and compensation';

  @override
  String get urgentDirectionsFuqarolikIstemolchi => 'Consumer rights';

  @override
  String get urgentDirectionsFuqarolikBankKredit =>
      'Bank, credit and microloans';

  @override
  String get urgentDirectionsFuqarolikSugurta => 'Insurance disputes';

  @override
  String get urgentDirectionsFuqarolikShaanObro =>
      'Protecting honour and reputation';

  @override
  String get urgentDirectionsFuqarolikVasiylikLayoqat =>
      'Guardianship and legal capacity';

  @override
  String get urgentDirectionsFuqarolikDavoSud =>
      'Filing a claim and court proceedings';

  @override
  String get urgentDirectionsFuqarolikSudQaroriIjro =>
      'Enforcing a court decision';

  @override
  String get urgentDirectionsYtxAvariyaJoyida =>
      'What to do at the accident scene';

  @override
  String get urgentDirectionsYtxAybdorniAniqlash =>
      'Finding who is at fault and expert review';

  @override
  String get urgentDirectionsYtxJabrlanuvchiHalok =>
      'Someone was injured or killed';

  @override
  String get urgentDirectionsYtxTovonPuli =>
      'Recovering damages and compensation';

  @override
  String get urgentDirectionsYtxSugurtaOsgoKasko => 'Insurance (OSGO, KASKO)';

  @override
  String get urgentDirectionsYtxMastHolda => 'Drunk driving';

  @override
  String get urgentDirectionsYtxGuvohnomaMahrum =>
      'Suspension of a driving licence';

  @override
  String get urgentDirectionsYtxJarimaShikoyat =>
      'Traffic fines and cancelling them';

  @override
  String get urgentDirectionsYtxJarimaxona => 'Car towed to an impound lot';

  @override
  String get urgentDirectionsOilaAjralish => 'Divorce';

  @override
  String get urgentDirectionsOilaAliment => 'Child support';

  @override
  String get urgentDirectionsOilaBolaYashashJoyi =>
      'Child upbringing and residence';

  @override
  String get urgentDirectionsOilaMulkBolish => 'Division of marital property';

  @override
  String get urgentDirectionsOilaOtalikOnalik =>
      'Establishing paternity or maternity';

  @override
  String get urgentDirectionsOilaAsrabOlish => 'Adoption';

  @override
  String get urgentDirectionsOilaVasiylikHomiylik => 'Guardianship and custody';

  @override
  String get urgentDirectionsOilaZorovonlik =>
      'Domestic violence, protection order';

  @override
  String get urgentDirectionsOilaOtaOnaHuquqi =>
      'Termination of parental rights';

  @override
  String get urgentDirectionsOilaNikohShartnomasi => 'Prenuptial agreement';

  @override
  String get urgentDirectionsOilaXorijiyOila =>
      'Family cases involving another country';

  @override
  String get urgentDirectionsMehnatNoqonuniyBosatish => 'Unlawful dismissal';

  @override
  String get urgentDirectionsMehnatIshHaqi => 'Unpaid wages';

  @override
  String get urgentDirectionsMehnatMehnatShartnomasi =>
      'Making and changing an employment contract';

  @override
  String get urgentDirectionsMehnatTatilIshVaqti => 'Leave and working hours';

  @override
  String get urgentDirectionsMehnatIntizomiyJazo => 'Disciplinary action';

  @override
  String get urgentDirectionsMehnatQisqartirish => 'Redundancy and payments';

  @override
  String get urgentDirectionsMehnatMehnatJarohati =>
      'Workplace injury and occupational disease';

  @override
  String get urgentDirectionsMehnatKamsitishTaqib =>
      'Discrimination and harassment';

  @override
  String get urgentDirectionsMehnatMehnatNizosiSud =>
      'Labour dispute commission and court';

  @override
  String get urgentDirectionsMehnatXorijdaIsh =>
      'Working abroad and migrant labour';

  @override
  String get urgentDirectionsMehnatPensiyaNafaqa => 'Pensions and benefits';

  @override
  String get urgentDirectionsTadbirkorlikRoyxatdanOtish =>
      'Opening, changing and closing a business';

  @override
  String get urgentDirectionsTadbirkorlikHamkorNizosi =>
      'Contract dispute with a partner';

  @override
  String get urgentDirectionsTadbirkorlikQarzUndirish =>
      'Collecting receivables';

  @override
  String get urgentDirectionsTadbirkorlikTekshiruvBosim =>
      'Inspections and pressure on a business';

  @override
  String get urgentDirectionsTadbirkorlikBankrotlik => 'Bankruptcy';

  @override
  String get urgentDirectionsTadbirkorlikLitsenziyaRuxsat =>
      'Licences and permits';

  @override
  String get urgentDirectionsTadbirkorlikDavlatXaridlari =>
      'Public procurement and tenders';

  @override
  String get urgentDirectionsTadbirkorlikTaSischilar =>
      'Founder and shareholding disputes';

  @override
  String get urgentDirectionsTadbirkorlikIntellektualMulk =>
      'Brand and intellectual property';

  @override
  String get urgentDirectionsTadbirkorlikInvestitsiyaXorijiy =>
      'Investment and foreign partners';

  @override
  String get urgentDirectionsSoliqBojxonaSoliqTekshiruvi => 'Tax audit';

  @override
  String get urgentDirectionsSoliqBojxonaSoliqQaroriShikoyat =>
      'Appealing a tax decision';

  @override
  String get urgentDirectionsSoliqBojxonaSoliqQarziJarima =>
      'Tax debt and penalties';

  @override
  String get urgentDirectionsSoliqBojxonaHisobRaqamBloklash =>
      'Bank account freeze';

  @override
  String get urgentDirectionsSoliqBojxonaQqsQaytarish => 'VAT refund';

  @override
  String get urgentDirectionsSoliqBojxonaJismoniyDeklaratsiya =>
      'Personal income and tax return';

  @override
  String get urgentDirectionsSoliqBojxonaImtiyozRejim =>
      'Tax benefits and special regimes';

  @override
  String get urgentDirectionsSoliqBojxonaBojxonaRasmiylashtirish =>
      'Customs clearance and shipping goods';

  @override
  String get urgentDirectionsSoliqBojxonaBojxonaTovarMusodara =>
      'Customs fines and seizure of goods';

  @override
  String get urgentDirectionsSoliqBojxonaSoliqJinoyati =>
      'Tax or customs crime charges';

  @override
  String get urgentDirectionsKochmasMulkOldiSotdi =>
      'Buying and selling a home';

  @override
  String get urgentDirectionsKochmasMulkHuquqRoyxat =>
      'Registering ownership (cadastre)';

  @override
  String get urgentDirectionsKochmasMulkYerNizosi => 'Land plot dispute';

  @override
  String get urgentDirectionsKochmasMulkBuzishKompensatsiya =>
      'Demolition and compensation';

  @override
  String get urgentDirectionsKochmasMulkIjara => 'Rent (flat, office, land)';

  @override
  String get urgentDirectionsKochmasMulkUlushliQurilish =>
      'Shared construction and developers';

  @override
  String get urgentDirectionsKochmasMulkIpoteka => 'Mortgage and collateral';

  @override
  String get urgentDirectionsKochmasMulkUydanChiqarish =>
      'Eviction and relocation';

  @override
  String get urgentDirectionsKochmasMulkOzboshimchaQurilish =>
      'Unauthorised construction and permits';

  @override
  String get urgentDirectionsKochmasMulkKopkvartiraliQoshni =>
      'Apartment buildings and neighbour disputes';

  @override
  String get voiceNoteRecord => 'Record a voice message';

  @override
  String get voiceNoteLabel => 'Voice message';

  @override
  String get voiceNoteRecHint => 'Recording · up to 10 minutes';

  @override
  String voiceNoteRecLeft(int seconds) {
    return '$seconds s left';
  }

  @override
  String get voiceNotePaused => 'Paused · you can carry on';

  @override
  String get voiceNotePause => 'Pause';

  @override
  String get voiceNoteResume => 'Resume';

  @override
  String get voiceNoteStop => 'Stop and listen';

  @override
  String get voiceNoteReview => 'Listen before sending';

  @override
  String get voiceNoteLimitReached => '10 minutes reached, recording stopped';

  @override
  String get voiceNoteDiscard => 'Delete the recording';

  @override
  String get voiceNotePlay => 'Play';

  @override
  String get voiceNoteSeek => 'Voice message position';

  @override
  String get voiceNoteSpeed => 'Playback speed';

  @override
  String get voiceNoteMicDeniedTitle => 'No microphone access';

  @override
  String get voiceNoteMicDeniedText =>
      'To record a voice message, allow Tezkor Himoya to use the microphone in your phone settings.';

  @override
  String get voiceNoteOpenSettings => 'Open settings';

  @override
  String get voiceNoteInCall =>
      'You can\'t record a voice message during a call';

  @override
  String get voiceNoteTooShort => 'The voice message is too short';

  @override
  String get voiceNoteFailed => 'Couldn\'t turn on the microphone';

  @override
  String get voiceNoteMini => 'Voice message';

  @override
  String get voiceTextAction => 'Transcribe';

  @override
  String get voiceTextLangTitle => 'What language is the voice message in?';

  @override
  String get voiceTextLangUz => 'Uzbek';

  @override
  String get voiceTextLangUzLatin => 'Uzbek (Latin)';

  @override
  String get voiceTextLangUzCyrl => 'Uzbek (Cyrillic)';

  @override
  String get voiceTextLangRu => 'Russian';

  @override
  String get voiceTextLangEn => 'English';

  @override
  String get voiceTextLangDownload => 'Downloads once';

  @override
  String get voiceTextLangSetup => 'Needs phone setup';

  @override
  String get voiceTextLoadingAudio => 'Loading the voice message…';

  @override
  String voiceTextModel(String lang) {
    return '$lang: downloading the language model';
  }

  @override
  String get voiceTextRunning => 'Transcribing…';

  @override
  String get voiceTextWaitNote =>
      'A long voice message can take a few minutes.';

  @override
  String voiceTextPercent(int percent) {
    return '$percent%';
  }

  @override
  String get voiceTextQueued => 'Queued';

  @override
  String get voiceTextOnDevice => 'Transcribed on this phone';

  @override
  String get voiceTextAutoNote => 'Automatic text, may contain mistakes';

  @override
  String get voiceTextLowConfidence =>
      'The text looks unreliable. Is the language right?';

  @override
  String get voiceTextChangeLang => 'Change language';

  @override
  String get voiceTextHide => 'Hide text';

  @override
  String get voiceTextShow => 'Show text';

  @override
  String get voiceTextMore => 'More';

  @override
  String get voiceTextCopy => 'Copy';

  @override
  String get voiceTextCopied => 'Text copied';

  @override
  String voiceTextA11y(String text) {
    return 'Transcribed on this phone: $text';
  }

  @override
  String get voiceTextErrLang => 'This phone can\'t transcribe this language.';

  @override
  String voiceTextErrSetup(String lang) {
    return 'The dictation language isn\'t installed ($lang): Settings → General → Keyboard → Dictation Languages.';
  }

  @override
  String get voiceTextErrDictationOff =>
      'Dictation is off: Settings → General → Keyboard → Enable Dictation.';

  @override
  String get voiceTextErrModelOffline =>
      'The language model needs the internet once to download.';

  @override
  String get voiceTextErrFormat => 'This voice message format can\'t be read.';

  @override
  String get voiceTextErrEmpty => 'No speech found in this voice message.';

  @override
  String voiceTextErrTooLong(int minutes) {
    return 'The message is too long. Up to $minutes minutes can be transcribed.';
  }

  @override
  String get voiceTextErrPermission => 'Speech recognition isn\'t allowed.';

  @override
  String get voiceTextOpenSettings => 'Open Settings';

  @override
  String get voiceTextErrBusy => 'The phone is busy. Try again shortly.';

  @override
  String get voiceTextErrFailed => 'Couldn\'t transcribe.';

  @override
  String get voiceTextByServer => 'Transcribed by Tezkor Himoya';

  @override
  String voiceTextA11yServer(String text) {
    return 'Transcribed by Tezkor Himoya: $text';
  }

  @override
  String get voiceTextErrNotParticipant =>
      'You\'re not a member of this chat. So it can\'t be transcribed.';

  @override
  String get voiceTextErrRateLimited => 'Too many requests. Try again shortly.';

  @override
  String get voiceTextErrSttUnavailable =>
      'Transcription is temporarily unavailable. Try again shortly.';

  @override
  String voiceTextRetryIn(String time) {
    return 'Retry · $time';
  }

  @override
  String get voiceTextErrNotFound =>
      'Voice message not found. It may have been deleted.';

  @override
  String get voiceTextErrLangRejected =>
      'This language can\'t be converted. Choose another language.';

  @override
  String get workspaceTitle => 'My files';

  @override
  String get workspaceCaseTitle => 'Case files';

  @override
  String get workspaceSearchHints =>
      'Type a file or folder name\nFile or folder name\nSearch';

  @override
  String get workspaceSearchClear => 'Clear search';

  @override
  String get workspaceFilterRecent => 'Recent';

  @override
  String get workspaceFilterStarred => 'Starred';

  @override
  String get workspacePathLabel => 'Location';

  @override
  String workspaceStorage(String used, String total) {
    return 'Storage: $used of $total';
  }

  @override
  String workspaceStorageAlmost(String used, String total) {
    return 'Storage almost full: $used of $total';
  }

  @override
  String workspaceStorageFull(String used, String total) {
    return 'Storage full: $used of $total';
  }

  @override
  String workspaceItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
      zero: 'Empty',
    );
    return '$_temp0';
  }

  @override
  String get workspaceScanPending => 'Being checked';

  @override
  String get workspaceScanBlocked => 'Unsafe file';

  @override
  String get workspaceScanPendingOpen =>
      'The file is being checked for safety. Open it a little later.';

  @override
  String get workspaceScanBlockedOpen =>
      'The file failed the safety check and can\'t be opened.';

  @override
  String get workspaceNewFolder => 'New folder';

  @override
  String workspaceNewFolderLead(String place) {
    return 'The folder will be created in “$place”.';
  }

  @override
  String get workspaceUpload => 'Upload';

  @override
  String get workspaceUploadTitle => 'Add files';

  @override
  String get workspaceUploadScan => 'Scan a document';

  @override
  String get workspaceUploadScanHint => 'With the camera, saved as a PDF';

  @override
  String get workspaceUploadGallery => 'From gallery';

  @override
  String get workspaceUploadGalleryHint => 'You can pick several photos';

  @override
  String get workspaceUploadFiles => 'Choose files';

  @override
  String workspaceUploadFilesHint(int mb) {
    return 'Several files, up to $mb MB each';
  }

  @override
  String workspaceScanName(String date) {
    return 'Scan $date';
  }

  @override
  String workspaceUploading(int done, int total) {
    return 'Uploading · $done of $total';
  }

  @override
  String get workspaceUploadStop => 'Stop';

  @override
  String workspaceUploaded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count files uploaded',
      one: '1 file uploaded',
    );
    return '$_temp0';
  }

  @override
  String workspaceUploadFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count files weren\'t uploaded',
      one: '1 file wasn\'t uploaded',
    );
    return '$_temp0';
  }

  @override
  String get workspaceErrQuota =>
      'Storage limit reached. Delete files you don\'t need and try again.';

  @override
  String get workspaceErrType => 'This file type isn\'t accepted';

  @override
  String workspaceErrTooBig(int mb) {
    return 'The file is larger than $mb MB';
  }

  @override
  String get workspaceErrEmpty => 'The file is empty';

  @override
  String get workspaceErrStopped => 'Stopped';

  @override
  String get workspaceErrPicker => 'Couldn\'t pick the file. Please try again.';

  @override
  String get workspaceEmptyRoot => 'No files yet';

  @override
  String get workspaceEmptyRootText =>
      'Keep your case documents here: scan them or upload from the gallery or your phone\'s files.';

  @override
  String get workspaceEmptyFolder => 'This folder is empty';

  @override
  String get workspaceEmptyFolderText =>
      'Upload a file or create a new folder inside.';

  @override
  String get workspaceRecentEmpty => 'No recent files';

  @override
  String get workspaceRecentEmptyText =>
      'The 10 most recently uploaded files appear here.';

  @override
  String get workspaceStarredEmpty => 'Nothing starred';

  @override
  String get workspaceStarredEmptyText =>
      'Star important files and folders from the “⋮” menu.';

  @override
  String workspaceSearchEmpty(String query) {
    return 'Nothing found for “$query”';
  }

  @override
  String get workspaceSearchEmptyText => 'Try another word.';

  @override
  String get workspaceForbiddenTitle => 'Not available yet';

  @override
  String get workspaceForbiddenText =>
      'Files open once your account is approved.';

  @override
  String get workspaceActions => 'Actions';

  @override
  String get workspaceMenuShare => 'Share';

  @override
  String get workspaceMenuComments => 'Comments';

  @override
  String get workspaceMenuVersions => 'Versions';

  @override
  String get workspaceMenuRename => 'Rename';

  @override
  String get workspaceMenuStar => 'Add star';

  @override
  String get workspaceMenuUnstar => 'Remove star';

  @override
  String get workspaceMenuMove => 'Move to another folder';

  @override
  String get workspaceFolderName => 'Folder name';

  @override
  String get workspaceFileName => 'File name';

  @override
  String get workspaceCreate => 'Create';

  @override
  String get workspaceNameEmpty => 'Enter a name';

  @override
  String get workspaceMoveTitle => 'Move where?';

  @override
  String get workspaceMoveTop => 'Top level';

  @override
  String workspaceMoved(String name) {
    return '“$name” moved';
  }

  @override
  String get workspaceSelectMove => 'Move';

  @override
  String workspaceMovedMany(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n files moved',
      one: '$n file moved',
    );
    return '$_temp0';
  }

  @override
  String workspaceMovedTo(String name, String folder) {
    return '“$name” moved to “$folder”';
  }

  @override
  String get workspaceMoveNewFolderHint => 'Create it and move there';

  @override
  String workspaceMoveSomeFailed(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Could not move $n files',
      one: 'Could not move $n file',
    );
    return '$_temp0';
  }

  @override
  String get workspaceDropHere => 'Drop on a folder';

  @override
  String workspaceDeleteTitle(String name) {
    return 'Delete “$name”?';
  }

  @override
  String get workspaceDeleteFileLead =>
      'The file will be deleted for good. This can\'t be undone.';

  @override
  String get workspaceDeleteFolderLead =>
      'The folder and everything in it will be deleted. This can\'t be undone.';

  @override
  String workspaceDeleteInside(String list) {
    return 'Inside: $list';
  }

  @override
  String workspaceFoldersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count folders',
      one: '1 folder',
    );
    return '$_temp0';
  }

  @override
  String workspaceFilesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count files',
      one: '1 file',
    );
    return '$_temp0';
  }

  @override
  String workspaceDeleted(String name) {
    return '“$name” deleted';
  }

  @override
  String get workspaceActionFailed => 'Couldn\'t complete the action';

  @override
  String get workspaceOpenFailed => 'Couldn\'t open the file';

  @override
  String get workspaceShareFailed => 'Couldn\'t share the file';

  @override
  String get workspaceOpening => 'Opening';

  @override
  String get workspaceFileTitle => 'File details';

  @override
  String workspaceFileAdded(String date) {
    return 'Added $date';
  }

  @override
  String workspaceCommentsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count comments',
      one: '1 comment',
      zero: 'No comments yet',
    );
    return '$_temp0';
  }

  @override
  String get workspaceCommentsHint => 'Write a note about the file';

  @override
  String get workspaceCommentsEmptyText =>
      'For example, which hearing it is for or what the client asked.';

  @override
  String get workspaceCommentAdd => 'Add';

  @override
  String workspaceVersionsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count versions',
      one: '1 version',
      zero: 'No versions yet',
    );
    return '$_temp0';
  }

  @override
  String workspaceVersionNumber(int number) {
    return 'Version $number';
  }

  @override
  String get workspaceVersionUnnamed => 'Version';

  @override
  String get workspaceVersionAdd => 'Save a version';

  @override
  String get workspaceVersionAddLead =>
      'The file\'s current state is saved to the version history with your note.';

  @override
  String get workspaceVersionNote => 'Note (optional)';

  @override
  String get workspaceVersionSaved => 'Version saved';

  @override
  String get workspaceVersionsEmptyText =>
      'Save a version before important changes.';

  @override
  String get workspaceSizeUnits => 'B|KB|MB|GB';

  @override
  String get workspaceScansFolder => 'Scanned documents';

  @override
  String workspaceScansCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n scans',
      one: '$n scan',
    );
    return '$_temp0';
  }

  @override
  String get workspaceScansEmpty => 'Scan a document with the camera';

  @override
  String get workspaceEmptyShowAll => 'Show all';

  @override
  String get workspaceClientFolderTag => 'Client folder';

  @override
  String get workspaceClientsRootTag => 'A separate folder for each client';

  @override
  String get workspaceChatFiles => 'Files from chat';

  @override
  String get workspaceChatFilesFailed => 'Couldn\'t load yet';

  @override
  String get workspaceChatFilesEmpty => 'No files in the chat yet';

  @override
  String workspaceChatVoices(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count voice',
      one: '$count voice',
    );
    return '$_temp0';
  }

  @override
  String get workspaceChatDocs => 'Documents';

  @override
  String get workspaceChatImages => 'Photos';

  @override
  String get workspaceChatVoicesTab => 'Voice';

  @override
  String get workspaceChatFilesNone => 'No files of this type';

  @override
  String get workspaceChatFromClient => 'Sent by client';

  @override
  String get workspaceChatFromMe => 'Sent by you';

  @override
  String get workspaceChatVoiceNote => 'Voice message';

  @override
  String get workspaceChatOpenChat => 'Open chat';

  @override
  String get workspaceChatTranscribing => 'Transcribing…';

  @override
  String get workspaceChatTranscribe => 'To text';

  @override
  String get workspaceSttConvert => 'Convert to text';

  @override
  String workspaceSttSelected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count selected',
      one: '$count selected',
    );
    return '$_temp0';
  }

  @override
  String get workspaceSttSelectAll => 'Select all';

  @override
  String get workspaceSttSelectCancel => 'Cancel selection';

  @override
  String workspaceSttSelectLimit(int max) {
    return 'You can select up to $max files at a time.';
  }

  @override
  String get workspaceSttQueued => 'In queue';

  @override
  String get workspaceSttProcessing => 'Converting';

  @override
  String get workspaceSttReady => 'Text ready';

  @override
  String get workspaceSttFailed => 'Failed';

  @override
  String get workspaceSttNotAudio => 'Not audio';

  @override
  String get workspaceSttHint =>
      'Long recordings may take several minutes. You can close the app. We will let you know when the text is ready.';

  @override
  String get workspaceSttLangTitle => 'What language is the recording in?';

  @override
  String get workspaceSttLangAuto => 'Automatic';

  @override
  String get workspaceSttLangUz => 'O\'zbekcha';

  @override
  String get workspaceSttLangRu => 'Русский';

  @override
  String get workspaceSttLangRuHint =>
      'If the recording is in Russian, choose «Русский».';

  @override
  String workspaceSttSheetLead(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count recordings will be converted to text.',
      one: '$count recording will be converted to text.',
    );
    return '$_temp0';
  }

  @override
  String workspaceSttSent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count recordings added to the queue',
      one: '$count recording added to the queue',
    );
    return '$_temp0';
  }

  @override
  String get workspaceSttAlreadyReady => 'The text is already ready';

  @override
  String workspaceSttSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count files are not audio. They will not be converted.',
      one: '$count file is not audio. It will not be converted.',
    );
    return '$_temp0';
  }

  @override
  String get workspaceSttRateTitle => 'Please wait a little';

  @override
  String get workspaceSttRateText => 'You can convert up to 60 files per hour.';

  @override
  String workspaceSttRateWait(String time) {
    return 'Try again in $time.';
  }

  @override
  String get workspaceSttForbidden =>
      'Converting to text is only available to verified advocates and lawyers.';

  @override
  String get workspaceSttFileForbidden =>
      'You do not have access to this file.';

  @override
  String get workspaceSttFileNotFound =>
      'File not found. It may have been deleted.';

  @override
  String get workspaceSttErrUnreadable =>
      'The file is damaged or its format is not supported.';

  @override
  String get workspaceSttErrTooLong =>
      'The recording is too long. The limit is 4 hours.';

  @override
  String get workspaceSttErrMissing => 'The file is no longer available.';

  @override
  String get workspaceSttErrStale => 'Conversion took too long. Try again.';

  @override
  String get workspaceSttErrBusy =>
      'The service is busy right now. Try again later.';

  @override
  String get workspaceSttErrFailed => 'Could not convert to text. Try again.';

  @override
  String get workspaceSttMenuView => 'View text';

  @override
  String get workspaceSttTitle => 'Recording text';

  @override
  String get workspaceSttMachine =>
      'This text was generated automatically. It may contain mistakes.';

  @override
  String get workspaceSttCopied => 'Text copied';

  @override
  String get workspaceSttShareFailed => 'Could not share the text';

  @override
  String get workspaceSttTabText => 'Text';

  @override
  String get workspaceSttTabTimes => 'By time';

  @override
  String get workspaceSttNoSpeech => 'No speech detected';

  @override
  String get workspaceSttNoSpeechText =>
      'The recording has no recognizable speech.';

  @override
  String get workspaceSttNotRequested => 'Not converted to text yet';

  @override
  String get workspaceSttNotRequestedText =>
      'Convert the recording and the text will appear here.';

  @override
  String get workspaceSttQueuedTitle => 'Waiting in the queue';

  @override
  String get workspaceSttProcessingTitle => 'Converting to text';

  @override
  String get workspaceSttFailedTitle => 'Conversion failed';

  @override
  String get workspaceSttLangNameUz => 'Uzbek';

  @override
  String get workspaceSttLangNameRu => 'Russian';

  @override
  String get workspaceSttExportTitle => 'Automatically generated text';

  @override
  String workspaceSttExportName(String name) {
    return '$name text';
  }

  @override
  String workspaceSttSeek(String time) {
    return 'Play from $time';
  }

  @override
  String get workspaceSttCaf =>
      'CAF recordings are not accepted. Save the recording as M4A or WAV.';

  @override
  String get workspaceSttOfferTitle => 'Recordings uploaded';

  @override
  String workspaceSttOfferText(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count recordings can be converted to text.',
      one: '$count recording can be converted to text.',
    );
    return '$_temp0';
  }
}
