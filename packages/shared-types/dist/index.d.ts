export declare const SUPPORTED_LOCALES: readonly ["ru", "en"];
export type Locale = (typeof SUPPORTED_LOCALES)[number];
export declare const DEFAULT_LOCALE: Locale;
export declare const SYSTEM_ROLES: readonly ["employee", "manager", "hr", "admin"];
export type SystemRole = (typeof SYSTEM_ROLES)[number];
export declare const AUTH_PROVIDERS: readonly ["local", "sso_placeholder"];
export type AuthProvider = (typeof AUTH_PROVIDERS)[number];
export type LocalizedText = Partial<Record<Locale, string>>;
export declare const HEADER_NAMES: {
    readonly tenantId: "x-tenant-id";
    readonly userId: "x-user-id";
    readonly email: "x-user-email";
    readonly roles: "x-user-roles";
    readonly permissions: "x-user-permissions";
    readonly locale: "x-user-locale";
    readonly requestId: "x-request-id";
    readonly surveyAccessToken: "x-survey-access-token";
};
export declare const PERMISSION_KEYS: readonly ["surveys.assigned.read", "surveys.complete", "surveys.draft.write", "surveys.submit", "surveys.status.read", "responses.own-history.read", "dashboards.team.read", "dashboards.tenant.read", "responses.team.read", "responses.individual.read", "responses.metrics.read", "templates.create", "templates.draft.update", "templates.publish", "templates.archive", "campaigns.create", "campaigns.activate", "campaigns.pause", "campaigns.recipients.read", "notifications.logs.read", "notifications.retry", "rules.manage", "risk-flags.read", "tenant.manage", "org.manage", "rbac.manage", "integrations.manage", "visibility.manage", "localization.manage", "exports.generate", "audit.read", "access-logs.read"];
export type PermissionKey = (typeof PERMISSION_KEYS)[number];
export interface ActorContext {
    tenantId: string;
    userId: string;
    email?: string;
    locale: Locale;
    roles: SystemRole[];
    permissions: PermissionKey[];
    authProvider: AuthProvider;
}
export interface RequestContext {
    requestId: string;
    actor?: ActorContext;
}
export interface ApiMeta {
    requestId: string;
    locale: Locale;
}
export interface ApiResponse<T> {
    data: T;
    meta: ApiMeta;
}
export interface AuthMeResponse {
    actor: ActorContext;
    directManagerScope: "direct_reports";
    authMode: "context-header-foundation";
}
export interface TenantContextResponse {
    tenantId: string;
    defaultLocale: Locale;
    enabledLocales: Locale[];
    managerScopeMode: "direct_reports";
    employeeCanViewOwnHistoryDefault: boolean;
}
export interface I18nConfigResponse {
    defaultLocale: Locale;
    enabledLocales: Locale[];
    fallbackLocale: Locale;
}
export type EmploymentStatus = "invited" | "active" | "inactive" | "terminated";
export type SurveyTemplateStatus = "draft" | "active" | "archived";
export type SurveyTemplateVersionStatus = "draft" | "published" | "archived";
export type SurveyQuestionType = "scale" | "nps" | "single_choice" | "multi_choice" | "text";
export type SurveyCampaignType = "manual" | "scheduled" | "event_based" | "hire_date_triggered";
export type SurveyCampaignStatus = "draft" | "active" | "paused" | "completed" | "archived";
export type CampaignRunType = "manual" | "scheduled" | "event_based" | "hire_date_triggered" | "reminder_sweep";
export type RecipientStatus = "pending" | "notified" | "opened" | "draft" | "submitted" | "expired";
export type SurveyInstanceStatus = "not_started" | "in_progress" | "draft" | "submitted" | "expired";
export type NotificationChannel = "email" | "slack";
export type NotificationEventType = "invite" | "reminder" | "completion_confirmation";
export type NotificationStatus = "queued" | "sent" | "failed" | "delivered";
export type SurveyAccessMode = "actor" | "signed_token";
export type RiskFlagType = "burnout" | "attrition" | "adaptation" | "satisfaction";
export type RiskFlagLevel = "low" | "medium" | "high";
export declare const EXPORT_FORMATS: readonly ["csv", "xlsx"];
export type ExportFormat = (typeof EXPORT_FORMATS)[number];
export declare const DASHBOARD_EXPORT_SCOPES: readonly ["hr", "manager"];
export type DashboardExportScope = (typeof DASHBOARD_EXPORT_SCOPES)[number];
export declare const QUESTION_CONDITION_OPERATORS: readonly ["equals", "not_equals", ">", ">=", "<", "<=", "in", "not_in", "contains_any", "contains_all"];
export type QuestionConditionOperator = (typeof QUESTION_CONDITION_OPERATORS)[number];
export type TemplateAnonymityMode = "named";
export declare const WORKER_QUEUE_NAMES: {
    readonly scheduler: "scheduler";
    readonly notifications: "notifications";
    readonly riskFlags: "risk-flags";
    readonly metrics: "metrics";
    readonly futureAi: "future-ai";
};
export type QueueName = "scheduler" | "notifications" | "risk-flags" | "metrics" | "future-ai";
export interface CampaignAudienceConfig {
    employmentStatuses?: EmploymentStatus[];
    departmentIds?: string[];
    teamIds?: string[];
    managerIds?: string[];
    userIds?: string[];
    includeInactive?: boolean;
}
export interface CampaignTriggerConfig {
    baseField?: "hire_date";
    offsetDays?: number;
    notificationChannels?: NotificationChannel[];
    reminderPolicy?: Record<string, unknown>;
    schedule?: Record<string, unknown>;
    eventKey?: string;
    [key: string]: unknown;
}
export interface CampaignVisibilitySnapshot {
    visibilityPolicyId: string | null;
    managerCanViewIndividualAnswers: boolean | null;
    hrCanViewIndividualAnswers: boolean | null;
    employeeCanViewOwnHistory: boolean | null;
    anonymityMode: TemplateAnonymityMode | null;
    policySnapshottedAt: Date | null;
}
export interface CampaignSummary extends CampaignVisibilitySnapshot {
    id: string;
    templateVersionId: string;
    templateId: string;
    templateCode: string;
    templateVersionNumber: number;
    name: string;
    campaignType: SurveyCampaignType;
    triggerConfig: CampaignTriggerConfig;
    audienceConfig: CampaignAudienceConfig;
    startAt: Date | null;
    endAt: Date | null;
    status: SurveyCampaignStatus;
    createdBy: string;
    createdAt: Date;
    updatedAt: Date;
    recipientCount: number;
    pendingRecipientCount: number;
    lastRunAt: Date | null;
}
export interface CampaignDetail extends CampaignSummary {
    templateVersionStatus: SurveyTemplateVersionStatus;
}
export interface CampaignRecipientPreviewUser {
    userId: string;
    email: string;
    firstName: string;
    lastName: string | null;
    locale: Locale;
    employmentStatus: EmploymentStatus;
    departmentId: string | null;
    teamId: string | null;
    managerId: string | null;
    dueAt: Date | null;
    occurrenceKey: string;
}
export interface CampaignRecipientPreview {
    campaignId: string;
    campaignType: SurveyCampaignType;
    estimatedRecipientCount: number;
    occurrenceKey: string;
    users: CampaignRecipientPreviewUser[];
}
export interface CampaignRecipientRecord {
    id: string;
    campaignId: string;
    userId: string;
    email: string;
    firstName: string;
    lastName: string | null;
    locale: Locale;
    status: RecipientStatus;
    occurrenceKey: string;
    dueAt: Date | null;
    reminderCount: number;
    createdAt: Date;
    surveyInstanceId: string | null;
    snapshotDepartmentId: string | null;
    snapshotDepartmentName: string | null;
    snapshotTeamId: string | null;
    snapshotTeamName: string | null;
    snapshotManagerUserId: string | null;
    snapshotManagerDisplayName: string | null;
}
export interface CampaignRunRecord {
    id: string;
    campaignId: string;
    occurrenceKey: string;
    runType: CampaignRunType | string;
    executedAt: Date;
    resultSummary: Record<string, unknown>;
}
export interface CampaignRunResult {
    campaign: CampaignDetail;
    run: CampaignRunRecord;
    createdRecipientCount: number;
    skippedRecipientCount: number;
    createdSurveyInstanceCount: number;
    createdNotificationEventCount: number;
}
export interface NotificationEventRecord {
    id: string;
    tenantId: string;
    recipientUserId: string;
    campaignId: string | null;
    surveyInstanceId: string | null;
    channel: NotificationChannel;
    eventType: NotificationEventType;
    status: NotificationStatus;
    payload: Record<string, unknown>;
    createdAt: Date;
    sentAt: Date | null;
    deliveryLogs?: DeliveryLogRecord[];
}
export interface DeliveryLogRecord {
    id: string;
    notificationEventId: string;
    providerResponse: Record<string, unknown>;
    errorCode: string | null;
    createdAt: Date;
}
export interface SchedulerCampaignJobPayload {
    tenantId: string;
    campaignId: string;
    occurrenceKey: string;
    runType: CampaignRunType | string;
    initiatedByUserId?: string;
    dryRun?: boolean;
}
export interface ReminderSweepJobPayload {
    tenantId: string;
    campaignId: string;
}
export interface NotificationDeliveryJobPayload {
    tenantId: string;
    notificationEventId: string;
}
export interface RiskFlagEvaluationJobPayload {
    tenantId: string;
    surveyInstanceId: string;
    initiatedByUserId?: string;
    reason: "submit" | "manual_recalculation";
}
export interface MetricsRefreshJobPayload {
    tenantId: string;
    surveyInstanceId: string;
    initiatedByUserId?: string;
    reason: "submit" | "manual_recalculation";
}
export interface SurveyAnswerInputRecord {
    questionId: string;
    answerValue: unknown;
}
export interface SurveyFormOptionRecord {
    id: string;
    optionKey: string;
    value: string;
    orderIndex: number;
    label: string;
}
export interface SurveyFormConditionRecord {
    id: string;
    sourceQuestionId: string;
    operator: QuestionConditionOperator;
    expectedValue: unknown;
}
export interface SurveyFormQuestionRecord {
    id: string;
    sectionId: string | null;
    questionKey: string;
    questionType: SurveyQuestionType;
    prompt: string;
    helpText: string | null;
    isRequired: boolean;
    orderIndex: number;
    config: Record<string, unknown>;
    options: SurveyFormOptionRecord[];
    conditions: SurveyFormConditionRecord[];
    isVisible: boolean;
}
export interface SurveyFormSectionRecord {
    id: string;
    orderIndex: number;
    title: string;
    description: string | null;
    questionIds: string[];
    visibleQuestionIds: string[];
}
export interface SurveyInstancePolicyFlags {
    employeeCanViewOwnHistory: boolean;
    anonymityMode: TemplateAnonymityMode | null;
    canSaveDraft: boolean;
    canSubmit: boolean;
    isReadOnly: boolean;
    isExpired: boolean;
    isSubmitted: boolean;
}
export interface SurveyInstanceAccessRecord {
    mode: SurveyAccessMode;
    signedAccessToken: string | null;
    tokenExpiresAt: Date | null;
}
export interface SurveyInstanceFormResponse {
    instance: {
        id: string;
        campaignId: string;
        recipientId: string;
        userId: string;
        templateVersionId: string;
        status: SurveyInstanceStatus;
        recipientStatus: RecipientStatus;
        dueAt: Date | null;
        startedAt: Date | null;
        submittedAt: Date | null;
    };
    template: {
        id: string;
        code: string;
        versionId: string;
        versionNumber: number;
        title: string;
        description: string | null;
    };
    locale: Locale;
    sections: SurveyFormSectionRecord[];
    questions: SurveyFormQuestionRecord[];
    visibleQuestionIds: string[];
    savedDraftAnswers: SurveyAnswerInputRecord[];
    submittedAnswers: SurveyAnswerInputRecord[];
    policyFlags: SurveyInstancePolicyFlags;
    access: SurveyInstanceAccessRecord;
}
export interface SurveyDraftSaveResponse {
    surveyInstanceId: string;
    status: SurveyInstanceStatus;
    recipientStatus: RecipientStatus;
    savedAt: Date;
    draftAnswerCount: number;
    visibleQuestionIds: string[];
}
export interface SurveySubmitResponse {
    surveyInstanceId: string;
    status: SurveyInstanceStatus;
    recipientStatus: RecipientStatus;
    submittedAt: Date;
    answerCount: number;
}
export interface SurveyVisibilityPolicyRecord {
    id: string;
    surveyTemplateId: string;
    managerCanViewIndividualAnswers: boolean;
    hrCanViewIndividualAnswers: boolean;
    employeeCanViewOwnHistory: boolean;
    anonymityMode: TemplateAnonymityMode;
    changedBy: string;
    createdAt: Date;
    updatedAt: Date;
}
export interface SurveyTemplateVersionSummary {
    id: string;
    surveyTemplateId: string;
    versionNumber: number;
    status: SurveyTemplateVersionStatus;
    changeNote: string | null;
    publishedAt: Date | null;
    immutableLockedAt: Date | null;
    createdBy: string;
    createdAt: Date;
    isCurrentPublished: boolean;
}
export interface SurveyTemplateSummary {
    id: string;
    code: string;
    nameI18n: LocalizedText;
    descriptionI18n: LocalizedText;
    category: string;
    status: SurveyTemplateStatus;
    createdBy: string;
    createdAt: Date;
    updatedAt: Date;
    latestVersionNumber: number | null;
    publishedVersionId: string | null;
    publishedVersionNumber: number | null;
    draftVersionCount: number;
    visibilityPolicy: SurveyVisibilityPolicyRecord | null;
}
export interface QuestionOptionRecord {
    id: string;
    questionId: string;
    optionKey: string;
    labelI18n: LocalizedText;
    value: string;
    orderIndex: number;
}
export interface QuestionConditionRecord {
    id: string;
    questionId: string;
    sourceQuestionId: string;
    operator: QuestionConditionOperator;
    expectedValue: unknown;
}
export interface SurveyQuestionRecord {
    id: string;
    templateVersionId: string;
    sectionId: string | null;
    questionKey: string;
    questionType: SurveyQuestionType;
    promptI18n: LocalizedText;
    helpTextI18n: LocalizedText;
    isRequired: boolean;
    orderIndex: number;
    config: Record<string, unknown>;
    options: QuestionOptionRecord[];
    conditions: QuestionConditionRecord[];
}
export interface SurveySectionRecord {
    id: string;
    templateVersionId: string;
    orderIndex: number;
    titleI18n: LocalizedText;
    descriptionI18n: LocalizedText;
}
export interface SurveyTemplateVersionDetail {
    id: string;
    surveyTemplateId: string;
    versionNumber: number;
    status: SurveyTemplateVersionStatus;
    changeNote: string | null;
    publishedAt: Date | null;
    immutableLockedAt: Date | null;
    createdBy: string;
    createdAt: Date;
    template: SurveyTemplateSummary;
    sections: SurveySectionRecord[];
    questions: SurveyQuestionRecord[];
}
export interface SurveyTemplateDetail {
    template: SurveyTemplateSummary;
    versions: SurveyTemplateVersionSummary[];
}
export interface PublishValidationIssue {
    code: string;
    message: string;
    path?: string;
    entityType?: "template" | "version" | "section" | "question" | "option" | "condition";
    entityId?: string;
}
export interface PublishValidationResult {
    versionId: string;
    isPublishable: boolean;
    errors: PublishValidationIssue[];
    warnings: PublishValidationIssue[];
}
export interface PublishTemplateVersionResponse {
    versionId: string;
    status: SurveyTemplateVersionStatus;
    publishedAt: Date;
    validation: PublishValidationResult;
}
export interface RuleConditionConfig {
    questionKey: string;
    operator: QuestionConditionOperator;
    value: unknown;
}
export interface RuleDefinitionConfig {
    all?: RuleConditionConfig[];
    any?: RuleConditionConfig[];
    level: RiskFlagLevel;
    reasons?: string[];
}
export interface RuleDefinitionRecord {
    id: string;
    tenantId: string;
    name: string;
    ruleType: RiskFlagType;
    config: RuleDefinitionConfig;
    isActive: boolean;
    createdAt: Date;
}
export interface RiskFlagRecord {
    id: string;
    tenantId: string;
    surveyInstanceId: string;
    userId: string;
    userEmail: string;
    userDisplayName: string;
    campaignId: string;
    flagType: RiskFlagType;
    flagLevel: RiskFlagLevel;
    reasons: string[];
    createdAt: Date;
    snapshotTeamId: string | null;
    snapshotTeamName: string | null;
    snapshotDepartmentId: string | null;
    snapshotDepartmentName: string | null;
}
export interface ResponseSummaryRecord {
    surveyInstanceId: string;
    campaignId: string;
    templateCode: string;
    templateVersionNumber: number;
    userId: string;
    userEmail: string;
    userDisplayName: string;
    submittedAt: Date;
    snapshotTeamId: string | null;
    snapshotTeamName: string | null;
    snapshotDepartmentId: string | null;
    snapshotDepartmentName: string | null;
    numericSummary: Record<string, number>;
    textSummary: Record<string, unknown>;
    riskFlags: Array<{
        flagType: RiskFlagType;
        flagLevel: RiskFlagLevel;
        reasons: string[];
    }>;
}
export interface ResponseDetailAnswerRecord {
    questionId: string;
    questionKey: string;
    questionType: SurveyQuestionType;
    prompt: string;
    helpText: string | null;
    answerValue: unknown;
    optionLabels: string[];
}
export interface ResponseDetailRecord {
    surveyInstanceId: string;
    campaignId: string;
    templateCode: string;
    templateVersionNumber: number;
    userId: string;
    userEmail: string;
    userDisplayName: string;
    submittedAt: Date;
    snapshotTeamId: string | null;
    snapshotTeamName: string | null;
    snapshotDepartmentId: string | null;
    snapshotDepartmentName: string | null;
    answers: ResponseDetailAnswerRecord[];
    riskFlags: Array<{
        flagType: RiskFlagType;
        flagLevel: RiskFlagLevel;
        reasons: string[];
    }>;
    visibilityPolicy: {
        managerCanViewIndividualAnswers: boolean | null;
        hrCanViewIndividualAnswers: boolean | null;
        employeeCanViewOwnHistory: boolean | null;
        anonymityMode: TemplateAnonymityMode | null;
    };
}
export interface HrDashboardResponse {
    completionRate: number | null;
    completionByCampaign: Array<{
        campaignId: string;
        campaignName: string;
        templateCode: string;
        issuedCount: number;
        submittedCount: number;
        completionRate: number;
    }>;
    averageScoresByTemplateAndDepartment: Array<{
        templateCode: string;
        departmentId: string | null;
        departmentName: string | null;
        responseCount: number;
        avgScores: Record<string, number>;
    }>;
    npsDistribution: Record<string, number>;
    riskFlagCounts: Record<string, number>;
    onboardingAdaptationTrend: Array<{
        periodKey: string;
        averageScore: number | null;
        responseCount: number;
    }>;
    departmentComparisons: Array<{
        departmentId: string | null;
        departmentName: string | null;
        responseCount: number;
        averageScore: number | null;
        completionRate: number | null;
    }>;
}
export interface ManagerDashboardResponse {
    teamCompletionRate: number | null;
    averageSatisfactionScore: number | null;
    activeFlagCounts: Record<string, number>;
    recentTrend: Array<{
        periodKey: string;
        responseCount: number;
        avgScores: Record<string, number>;
        riskFlagCounts: Record<string, number>;
    }>;
    pendingSurveys: Array<{
        surveyInstanceId: string;
        recipientId: string;
        userId: string;
        userEmail: string;
        userDisplayName: string;
        dueAt: Date | null;
        status: SurveyInstanceStatus;
        recipientStatus: RecipientStatus;
    }>;
    flaggedCases: Array<{
        surveyInstanceId: string;
        userId: string;
        userEmail: string;
        userDisplayName: string;
        flagType: RiskFlagType;
        flagLevel: RiskFlagLevel;
        reasons: string[];
        createdAt: Date;
    }>;
}
export declare function getRiskFlagLevelWeight(level: RiskFlagLevel): 3 | 2 | 1;
export declare function normalizeRuleDefinitionConfig(value: unknown): RuleDefinitionConfig;
export declare function evaluateRuleDefinition(config: RuleDefinitionConfig, answersByQuestionKey: Record<string, unknown>): {
    matched: boolean;
    matchedConditions: RuleConditionConfig[];
};
export declare function evaluateRuleCondition(actualValue: unknown, operator: QuestionConditionOperator, expectedValue: unknown): boolean;
export interface QueueJobEnvelope<TPayload> {
    tenantId: string;
    jobName: string;
    payload: TPayload;
}
export interface FutureAiPayloadPlaceholder {
    surveyInstanceId: string;
    tenantId: string;
    payloadVersion: "v1-placeholder";
}
export declare const ROLE_DEFAULT_PERMISSIONS: Record<SystemRole, PermissionKey[]>;
