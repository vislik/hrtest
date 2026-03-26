"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.ROLE_DEFAULT_PERMISSIONS = exports.WORKER_QUEUE_NAMES = exports.QUESTION_CONDITION_OPERATORS = exports.DASHBOARD_EXPORT_SCOPES = exports.EXPORT_FORMATS = exports.PERMISSION_KEYS = exports.HEADER_NAMES = exports.AUTH_PROVIDERS = exports.SYSTEM_ROLES = exports.DEFAULT_LOCALE = exports.SUPPORTED_LOCALES = void 0;
exports.getRiskFlagLevelWeight = getRiskFlagLevelWeight;
exports.normalizeRuleDefinitionConfig = normalizeRuleDefinitionConfig;
exports.evaluateRuleDefinition = evaluateRuleDefinition;
exports.evaluateRuleCondition = evaluateRuleCondition;
exports.SUPPORTED_LOCALES = ["ru", "en"];
exports.DEFAULT_LOCALE = "ru";
exports.SYSTEM_ROLES = ["employee", "manager", "hr", "admin"];
exports.AUTH_PROVIDERS = ["local", "sso_placeholder"];
exports.HEADER_NAMES = {
    tenantId: "x-tenant-id",
    userId: "x-user-id",
    email: "x-user-email",
    roles: "x-user-roles",
    permissions: "x-user-permissions",
    locale: "x-user-locale",
    requestId: "x-request-id",
    surveyAccessToken: "x-survey-access-token"
};
exports.PERMISSION_KEYS = [
    "surveys.assigned.read",
    "surveys.complete",
    "surveys.draft.write",
    "surveys.submit",
    "surveys.status.read",
    "responses.own-history.read",
    "dashboards.team.read",
    "dashboards.tenant.read",
    "responses.team.read",
    "responses.individual.read",
    "responses.metrics.read",
    "templates.create",
    "templates.draft.update",
    "templates.publish",
    "templates.archive",
    "campaigns.create",
    "campaigns.activate",
    "campaigns.pause",
    "campaigns.recipients.read",
    "notifications.logs.read",
    "notifications.retry",
    "rules.manage",
    "risk-flags.read",
    "tenant.manage",
    "org.manage",
    "rbac.manage",
    "integrations.manage",
    "visibility.manage",
    "localization.manage",
    "exports.generate",
    "audit.read",
    "access-logs.read"
];
exports.EXPORT_FORMATS = ["csv", "xlsx"];
exports.DASHBOARD_EXPORT_SCOPES = ["hr", "manager"];
exports.QUESTION_CONDITION_OPERATORS = [
    "equals",
    "not_equals",
    ">",
    ">=",
    "<",
    "<=",
    "in",
    "not_in",
    "contains_any",
    "contains_all"
];
exports.WORKER_QUEUE_NAMES = {
    scheduler: "scheduler",
    notifications: "notifications",
    riskFlags: "risk-flags",
    metrics: "metrics",
    futureAi: "future-ai"
};
function getRiskFlagLevelWeight(level) {
    if (level === "high") {
        return 3;
    }
    if (level === "medium") {
        return 2;
    }
    return 1;
}
function normalizeRuleDefinitionConfig(value) {
    if (!value || typeof value !== "object" || Array.isArray(value)) {
        throw new Error("Rule config must be an object.");
    }
    const record = value;
    const all = normalizeRuleConditionArray(record.all);
    const any = normalizeRuleConditionArray(record.any);
    const level = normalizeRiskFlagLevel(record.level);
    const reasons = normalizeReasons(record.reasons);
    if (!all && !any) {
        throw new Error('Rule config must define at least one of "all" or "any".');
    }
    return {
        all,
        any,
        level,
        reasons
    };
}
function evaluateRuleDefinition(config, answersByQuestionKey) {
    const allMatched = config.all
        ? config.all.every((condition) => evaluateRuleCondition(answersByQuestionKey[condition.questionKey], condition.operator, condition.value))
        : true;
    const anyMatched = config.any
        ? config.any.some((condition) => evaluateRuleCondition(answersByQuestionKey[condition.questionKey], condition.operator, condition.value))
        : true;
    const matchedConditions = [
        ...(config.all ?? []),
        ...(config.any ?? []).filter((condition) => evaluateRuleCondition(answersByQuestionKey[condition.questionKey], condition.operator, condition.value))
    ];
    return {
        matched: allMatched && anyMatched,
        matchedConditions
    };
}
function evaluateRuleCondition(actualValue, operator, expectedValue) {
    if (actualValue === undefined || actualValue === null) {
        return false;
    }
    switch (operator) {
        case "equals":
            return actualValue === expectedValue;
        case "not_equals":
            return actualValue !== expectedValue;
        case ">":
            return typeof actualValue === "number" && typeof expectedValue === "number" && actualValue > expectedValue;
        case ">=":
            return typeof actualValue === "number" && typeof expectedValue === "number" && actualValue >= expectedValue;
        case "<":
            return typeof actualValue === "number" && typeof expectedValue === "number" && actualValue < expectedValue;
        case "<=":
            return typeof actualValue === "number" && typeof expectedValue === "number" && actualValue <= expectedValue;
        case "in":
            return Array.isArray(expectedValue) && expectedValue.includes(actualValue);
        case "not_in":
            return Array.isArray(expectedValue) && !expectedValue.includes(actualValue);
        case "contains_any":
            return (Array.isArray(actualValue) &&
                Array.isArray(expectedValue) &&
                expectedValue.some((candidate) => actualValue.includes(candidate)));
        case "contains_all":
            return (Array.isArray(actualValue) &&
                Array.isArray(expectedValue) &&
                expectedValue.every((candidate) => actualValue.includes(candidate)));
        default:
            return false;
    }
}
function normalizeRuleConditionArray(value) {
    if (value === undefined || value === null) {
        return undefined;
    }
    if (!Array.isArray(value) || value.length === 0) {
        throw new Error("Rule condition groups must be non-empty arrays when provided.");
    }
    return value.map((entry) => normalizeRuleCondition(entry));
}
function normalizeRuleCondition(value) {
    if (!value || typeof value !== "object" || Array.isArray(value)) {
        throw new Error("Each rule condition must be an object.");
    }
    const record = value;
    const questionKeyRaw = record.questionKey ?? record.question_key;
    if (typeof questionKeyRaw !== "string" || questionKeyRaw.trim().length === 0) {
        throw new Error("Each rule condition must include a non-empty questionKey.");
    }
    if (typeof record.operator !== "string" ||
        !exports.QUESTION_CONDITION_OPERATORS.includes(record.operator)) {
        throw new Error("Each rule condition must include a supported operator.");
    }
    return {
        questionKey: questionKeyRaw.trim(),
        operator: record.operator,
        value: record.value
    };
}
function normalizeRiskFlagLevel(value) {
    if (value === "low" || value === "medium" || value === "high") {
        return value;
    }
    throw new Error('Rule config "level" must be one of: low, medium, high.');
}
function normalizeReasons(value) {
    if (value === undefined || value === null) {
        return undefined;
    }
    if (!Array.isArray(value)) {
        throw new Error('Rule config "reasons" must be an array of strings when provided.');
    }
    const reasons = value
        .filter((entry) => typeof entry === "string")
        .map((entry) => entry.trim())
        .filter(Boolean);
    return reasons.length > 0 ? reasons : undefined;
}
exports.ROLE_DEFAULT_PERMISSIONS = {
    employee: [
        "surveys.assigned.read",
        "surveys.complete",
        "surveys.draft.write",
        "surveys.submit",
        "surveys.status.read"
    ],
    manager: [
        "surveys.assigned.read",
        "surveys.complete",
        "surveys.draft.write",
        "surveys.submit",
        "surveys.status.read",
        "dashboards.team.read",
        "responses.team.read",
        "responses.individual.read",
        "responses.metrics.read",
        "campaigns.recipients.read",
        "risk-flags.read"
    ],
    hr: [
        "surveys.assigned.read",
        "surveys.complete",
        "surveys.draft.write",
        "surveys.submit",
        "surveys.status.read",
        "dashboards.team.read",
        "dashboards.tenant.read",
        "responses.team.read",
        "responses.individual.read",
        "responses.metrics.read",
        "templates.create",
        "templates.draft.update",
        "templates.publish",
        "templates.archive",
        "campaigns.create",
        "campaigns.activate",
        "campaigns.pause",
        "campaigns.recipients.read",
        "notifications.logs.read",
        "notifications.retry",
        "rules.manage",
        "risk-flags.read",
        "visibility.manage",
        "exports.generate",
        "audit.read",
        "access-logs.read"
    ],
    admin: [
        "surveys.assigned.read",
        "surveys.complete",
        "surveys.draft.write",
        "surveys.submit",
        "surveys.status.read",
        "tenant.manage",
        "org.manage",
        "rbac.manage",
        "integrations.manage",
        "visibility.manage",
        "localization.manage",
        "audit.read",
        "access-logs.read"
    ]
};
//# sourceMappingURL=index.js.map