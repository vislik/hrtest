import { DEFAULT_LOCALE, SUPPORTED_LOCALES, type Locale } from "@mvp-surveys/shared-types";

export const UI_MESSAGES = {
  ru: {
    appName: "Платформа опросов сотрудников",
    foundationLabel: "Foundation MVP",
    welcomeTitle: "Модульный монолит для HR-опросов",
    welcomeDescription:
      "Фаза 1 поднимает tenant-aware foundation, auth/RBAC каркас, локализацию и рабочие runtime-скелеты.",
    localeLabel: "Язык",
    apiLabel: "API foundation",
    webLabel: "Web foundation",
    workerLabel: "Worker foundation",
    signInTitle: "Контур авторизации",
    signInDescription:
      "На этой фазе доступен только foundation-слой: invite/local auth и SSO остаются следующими шагами."
  },
  en: {
    appName: "Employee Survey Platform",
    foundationLabel: "Foundation MVP",
    welcomeTitle: "Modular monolith for employee surveys",
    welcomeDescription:
      "Phase 1 establishes the tenant-aware foundation, auth/RBAC scaffolding, localization, and runtime skeletons.",
    localeLabel: "Language",
    apiLabel: "API foundation",
    webLabel: "Web foundation",
    workerLabel: "Worker foundation",
    signInTitle: "Authentication foundation",
    signInDescription:
      "This phase only provides the foundation layer: invite/local auth and SSO remain later steps."
  }
} as const;

export function resolveLocale(locale?: string | null): Locale {
  if (locale && SUPPORTED_LOCALES.includes(locale as Locale)) {
    return locale as Locale;
  }

  return DEFAULT_LOCALE;
}

export function getMessages(locale?: string | null) {
  return UI_MESSAGES[resolveLocale(locale)];
}

export function getEnabledLocales(): Locale[] {
  return [...SUPPORTED_LOCALES];
}
