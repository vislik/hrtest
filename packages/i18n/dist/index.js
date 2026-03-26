"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.UI_MESSAGES = void 0;
exports.resolveLocale = resolveLocale;
exports.getMessages = getMessages;
exports.getEnabledLocales = getEnabledLocales;
const shared_types_1 = require("@mvp-surveys/shared-types");
exports.UI_MESSAGES = {
    ru: {
        appName: "Платформа опросов сотрудников",
        foundationLabel: "Foundation MVP",
        welcomeTitle: "Модульный монолит для HR-опросов",
        welcomeDescription: "Фаза 1 поднимает tenant-aware foundation, auth/RBAC каркас, локализацию и рабочие runtime-скелеты.",
        localeLabel: "Язык",
        apiLabel: "API foundation",
        webLabel: "Web foundation",
        workerLabel: "Worker foundation",
        signInTitle: "Контур авторизации",
        signInDescription: "На этой фазе доступен только foundation-слой: invite/local auth и SSO остаются следующими шагами."
    },
    en: {
        appName: "Employee Survey Platform",
        foundationLabel: "Foundation MVP",
        welcomeTitle: "Modular monolith for employee surveys",
        welcomeDescription: "Phase 1 establishes the tenant-aware foundation, auth/RBAC scaffolding, localization, and runtime skeletons.",
        localeLabel: "Language",
        apiLabel: "API foundation",
        webLabel: "Web foundation",
        workerLabel: "Worker foundation",
        signInTitle: "Authentication foundation",
        signInDescription: "This phase only provides the foundation layer: invite/local auth and SSO remain later steps."
    }
};
function resolveLocale(locale) {
    if (locale && shared_types_1.SUPPORTED_LOCALES.includes(locale)) {
        return locale;
    }
    return shared_types_1.DEFAULT_LOCALE;
}
function getMessages(locale) {
    return exports.UI_MESSAGES[resolveLocale(locale)];
}
function getEnabledLocales() {
    return [...shared_types_1.SUPPORTED_LOCALES];
}
//# sourceMappingURL=index.js.map