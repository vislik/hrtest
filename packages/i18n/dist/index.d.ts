import { type Locale } from "@mvp-surveys/shared-types";
export declare const UI_MESSAGES: {
    readonly ru: {
        readonly appName: "Платформа опросов сотрудников";
        readonly foundationLabel: "Foundation MVP";
        readonly welcomeTitle: "Модульный монолит для HR-опросов";
        readonly welcomeDescription: "Фаза 1 поднимает tenant-aware foundation, auth/RBAC каркас, локализацию и рабочие runtime-скелеты.";
        readonly localeLabel: "Язык";
        readonly apiLabel: "API foundation";
        readonly webLabel: "Web foundation";
        readonly workerLabel: "Worker foundation";
        readonly signInTitle: "Контур авторизации";
        readonly signInDescription: "На этой фазе доступен только foundation-слой: invite/local auth и SSO остаются следующими шагами.";
    };
    readonly en: {
        readonly appName: "Employee Survey Platform";
        readonly foundationLabel: "Foundation MVP";
        readonly welcomeTitle: "Modular monolith for employee surveys";
        readonly welcomeDescription: "Phase 1 establishes the tenant-aware foundation, auth/RBAC scaffolding, localization, and runtime skeletons.";
        readonly localeLabel: "Language";
        readonly apiLabel: "API foundation";
        readonly webLabel: "Web foundation";
        readonly workerLabel: "Worker foundation";
        readonly signInTitle: "Authentication foundation";
        readonly signInDescription: "This phase only provides the foundation layer: invite/local auth and SSO remain later steps.";
    };
};
export declare function resolveLocale(locale?: string | null): Locale;
export declare function getMessages(locale?: string | null): {
    readonly appName: "Платформа опросов сотрудников";
    readonly foundationLabel: "Foundation MVP";
    readonly welcomeTitle: "Модульный монолит для HR-опросов";
    readonly welcomeDescription: "Фаза 1 поднимает tenant-aware foundation, auth/RBAC каркас, локализацию и рабочие runtime-скелеты.";
    readonly localeLabel: "Язык";
    readonly apiLabel: "API foundation";
    readonly webLabel: "Web foundation";
    readonly workerLabel: "Worker foundation";
    readonly signInTitle: "Контур авторизации";
    readonly signInDescription: "На этой фазе доступен только foundation-слой: invite/local auth и SSO остаются следующими шагами.";
} | {
    readonly appName: "Employee Survey Platform";
    readonly foundationLabel: "Foundation MVP";
    readonly welcomeTitle: "Modular monolith for employee surveys";
    readonly welcomeDescription: "Phase 1 establishes the tenant-aware foundation, auth/RBAC scaffolding, localization, and runtime skeletons.";
    readonly localeLabel: "Language";
    readonly apiLabel: "API foundation";
    readonly webLabel: "Web foundation";
    readonly workerLabel: "Worker foundation";
    readonly signInTitle: "Authentication foundation";
    readonly signInDescription: "This phase only provides the foundation layer: invite/local auth and SSO remain later steps.";
};
export declare function getEnabledLocales(): Locale[];
