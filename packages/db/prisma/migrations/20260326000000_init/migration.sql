CREATE TYPE "Locale" AS ENUM ('ru', 'en');
CREATE TYPE "EmploymentStatus" AS ENUM ('invited', 'active', 'inactive', 'terminated');
CREATE TYPE "SystemRole" AS ENUM ('employee', 'manager', 'hr', 'admin');
CREATE TYPE "PermissionEffect" AS ENUM ('allow', 'deny');
CREATE TYPE "TemplateContainerStatus" AS ENUM ('draft', 'active', 'archived');
CREATE TYPE "TemplateVersionStatus" AS ENUM ('draft', 'published', 'archived');
CREATE TYPE "QuestionType" AS ENUM ('scale', 'nps', 'single_choice', 'multi_choice', 'text');
CREATE TYPE "CampaignType" AS ENUM ('manual', 'scheduled', 'event_based', 'hire_date_triggered');
CREATE TYPE "CampaignStatus" AS ENUM ('draft', 'active', 'paused', 'completed', 'archived');
CREATE TYPE "RecipientStatus" AS ENUM ('pending', 'notified', 'opened', 'draft', 'submitted', 'expired');
CREATE TYPE "SurveyInstanceStatus" AS ENUM ('not_started', 'in_progress', 'submitted', 'expired');
CREATE TYPE "NotificationChannel" AS ENUM ('email', 'slack');
CREATE TYPE "NotificationEventType" AS ENUM ('invite', 'reminder', 'completion_confirmation');
CREATE TYPE "NotificationStatus" AS ENUM ('queued', 'sent', 'failed', 'delivered');
CREATE TYPE "RiskFlagType" AS ENUM ('burnout', 'attrition', 'adaptation', 'satisfaction');
CREATE TYPE "RiskFlagLevel" AS ENUM ('low', 'medium', 'high');
CREATE TYPE "AiAnalysisStatus" AS ENUM ('queued', 'processing', 'completed', 'failed');

CREATE TABLE "Tenant" (
  "id" UUID NOT NULL,
  "name" TEXT NOT NULL,
  "slug" TEXT NOT NULL,
  "defaultLocale" "Locale" NOT NULL DEFAULT 'ru',
  "enabledLocales" JSONB NOT NULL,
  "branding" JSONB NOT NULL DEFAULT '{}',
  "anonymityPolicy" JSONB NOT NULL DEFAULT '{}',
  "createdAt" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
  "updatedAt" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT "Tenant_pkey" PRIMARY KEY ("id")
);

CREATE UNIQUE INDEX "Tenant_slug_key" ON "Tenant"("slug");
CREATE UNIQUE INDEX "Tenant_id_slug_key" ON "Tenant"("id", "slug");

CREATE TABLE "TenantSettings" (
  "id" UUID NOT NULL,
  "tenantId" UUID NOT NULL,
  "timezone" TEXT NOT NULL DEFAULT 'Europe/Moscow',
  "surveyLinkTtlHours" INTEGER NOT NULL DEFAULT 168,
  "reminderPolicyDefault" JSONB NOT NULL DEFAULT '{}',
  "exportEnabled" BOOLEAN NOT NULL DEFAULT true,
  "slackEnabled" BOOLEAN NOT NULL DEFAULT true,
  "teamsEnabled" BOOLEAN NOT NULL DEFAULT false,
  "employeeHistoryVisibilityDefault" BOOLEAN NOT NULL DEFAULT false,
  "managerScopeMode" TEXT NOT NULL DEFAULT 'direct_reports',
  "createdAt" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
  "updatedAt" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT "TenantSettings_pkey" PRIMARY KEY ("id"),
  CONSTRAINT "TenantSettings_tenantId_fkey" FOREIGN KEY ("tenantId") REFERENCES "Tenant"("id") ON DELETE CASCADE ON UPDATE CASCADE
);

CREATE UNIQUE INDEX "TenantSettings_tenantId_key" ON "TenantSettings"("tenantId");

CREATE TABLE "Department" (
  "id" UUID NOT NULL,
  "tenantId" UUID NOT NULL,
  "name" TEXT NOT NULL,
  "externalRef" TEXT,
  "createdAt" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
  "updatedAt" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT "Department_pkey" PRIMARY KEY ("id"),
  CONSTRAINT "Department_tenantId_fkey" FOREIGN KEY ("tenantId") REFERENCES "Tenant"("id") ON DELETE CASCADE ON UPDATE CASCADE
);

CREATE UNIQUE INDEX "Department_tenantId_id_key" ON "Department"("tenantId", "id");
CREATE UNIQUE INDEX "Department_tenantId_name_key" ON "Department"("tenantId", "name");

CREATE TABLE "Team" (
  "id" UUID NOT NULL,
  "tenantId" UUID NOT NULL,
  "departmentId" UUID,
  "name" TEXT NOT NULL,
  "managerUserId" UUID,
  "createdAt" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
  "updatedAt" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT "Team_pkey" PRIMARY KEY ("id"),
  CONSTRAINT "Team_tenantId_fkey" FOREIGN KEY ("tenantId") REFERENCES "Tenant"("id") ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT "Team_tenant_department_fkey" FOREIGN KEY ("tenantId", "departmentId") REFERENCES "Department"("tenantId", "id") ON DELETE RESTRICT ON UPDATE CASCADE
);

CREATE UNIQUE INDEX "Team_tenantId_id_key" ON "Team"("tenantId", "id");
CREATE UNIQUE INDEX "Team_tenant_department_name_key" ON "Team"("tenantId", "departmentId", "name");
CREATE INDEX "Team_tenant_manager_idx" ON "Team"("tenantId", "managerUserId");

CREATE TABLE "User" (
  "id" UUID NOT NULL,
  "tenantId" UUID NOT NULL,
  "email" TEXT NOT NULL,
  "firstName" TEXT NOT NULL,
  "lastName" TEXT,
  "locale" "Locale" NOT NULL DEFAULT 'ru',
  "employmentStatus" "EmploymentStatus" NOT NULL DEFAULT 'invited',
  "hireDate" DATE,
  "terminationDate" DATE,
  "departmentId" UUID,
  "teamId" UUID,
  "managerId" UUID,
  "slackUserId" TEXT,
  "authProvider" TEXT NOT NULL DEFAULT 'local',
  "isActive" BOOLEAN NOT NULL DEFAULT true,
  "createdAt" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
  "updatedAt" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT "User_pkey" PRIMARY KEY ("id"),
  CONSTRAINT "User_tenantId_fkey" FOREIGN KEY ("tenantId") REFERENCES "Tenant"("id") ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT "User_tenant_department_fkey" FOREIGN KEY ("tenantId", "departmentId") REFERENCES "Department"("tenantId", "id") ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT "User_tenant_team_fkey" FOREIGN KEY ("tenantId", "teamId") REFERENCES "Team"("tenantId", "id") ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT "User_tenant_manager_fkey" FOREIGN KEY ("tenantId", "managerId") REFERENCES "User"("tenantId", "id") ON DELETE RESTRICT ON UPDATE CASCADE
);

CREATE UNIQUE INDEX "User_tenantId_id_key" ON "User"("tenantId", "id");
CREATE UNIQUE INDEX "User_tenantId_email_key" ON "User"("tenantId", "email");
CREATE INDEX "User_tenant_manager_idx" ON "User"("tenantId", "managerId");
CREATE INDEX "User_tenant_team_idx" ON "User"("tenantId", "teamId");

ALTER TABLE "Team"
  ADD CONSTRAINT "Team_tenant_manager_user_fkey" FOREIGN KEY ("tenantId", "managerUserId")
  REFERENCES "User"("tenantId", "id") ON DELETE RESTRICT ON UPDATE CASCADE;

CREATE TABLE "UserRole" (
  "id" UUID NOT NULL,
  "tenantId" UUID NOT NULL,
  "userId" UUID NOT NULL,
  "roleKey" "SystemRole" NOT NULL,
  "createdAt" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT "UserRole_pkey" PRIMARY KEY ("id"),
  CONSTRAINT "UserRole_tenantId_fkey" FOREIGN KEY ("tenantId") REFERENCES "Tenant"("id") ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT "UserRole_tenant_user_fkey" FOREIGN KEY ("tenantId", "userId") REFERENCES "User"("tenantId", "id") ON DELETE CASCADE ON UPDATE CASCADE
);

CREATE UNIQUE INDEX "UserRole_tenantId_id_key" ON "UserRole"("tenantId", "id");
CREATE UNIQUE INDEX "UserRole_tenant_user_role_key" ON "UserRole"("tenantId", "userId", "roleKey");

CREATE TABLE "Permission" (
  "id" UUID NOT NULL,
  "tenantId" UUID NOT NULL,
  "roleKey" "SystemRole" NOT NULL,
  "permissionKey" TEXT NOT NULL,
  "effect" "PermissionEffect" NOT NULL,
  "createdAt" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT "Permission_pkey" PRIMARY KEY ("id"),
  CONSTRAINT "Permission_tenantId_fkey" FOREIGN KEY ("tenantId") REFERENCES "Tenant"("id") ON DELETE CASCADE ON UPDATE CASCADE
);

CREATE UNIQUE INDEX "Permission_tenantId_id_key" ON "Permission"("tenantId", "id");
CREATE UNIQUE INDEX "Permission_tenant_role_permission_key" ON "Permission"("tenantId", "roleKey", "permissionKey");

CREATE TABLE "SurveyTemplate" (
  "id" UUID NOT NULL,
  "tenantId" UUID NOT NULL,
  "code" TEXT NOT NULL,
  "nameI18n" JSONB NOT NULL,
  "descriptionI18n" JSONB NOT NULL DEFAULT '{}',
  "category" TEXT NOT NULL,
  "status" "TemplateContainerStatus" NOT NULL DEFAULT 'draft',
  "createdBy" UUID NOT NULL,
  "createdAt" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
  "updatedAt" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT "SurveyTemplate_pkey" PRIMARY KEY ("id"),
  CONSTRAINT "SurveyTemplate_tenantId_fkey" FOREIGN KEY ("tenantId") REFERENCES "Tenant"("id") ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT "SurveyTemplate_tenant_creator_fkey" FOREIGN KEY ("tenantId", "createdBy") REFERENCES "User"("tenantId", "id") ON DELETE RESTRICT ON UPDATE CASCADE
);

CREATE UNIQUE INDEX "SurveyTemplate_tenantId_id_key" ON "SurveyTemplate"("tenantId", "id");
CREATE UNIQUE INDEX "SurveyTemplate_tenantId_code_key" ON "SurveyTemplate"("tenantId", "code");

CREATE TABLE "SurveyTemplateVersion" (
  "id" UUID NOT NULL,
  "tenantId" UUID NOT NULL,
  "surveyTemplateId" UUID NOT NULL,
  "versionNumber" INTEGER NOT NULL,
  "status" "TemplateVersionStatus" NOT NULL DEFAULT 'draft',
  "changeNote" TEXT,
  "publishedAt" TIMESTAMPTZ,
  "immutableLockedAt" TIMESTAMPTZ,
  "createdBy" UUID NOT NULL,
  "createdAt" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT "SurveyTemplateVersion_pkey" PRIMARY KEY ("id"),
  CONSTRAINT "SurveyTemplateVersion_tenantId_fkey" FOREIGN KEY ("tenantId") REFERENCES "Tenant"("id") ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT "SurveyTemplateVersion_tenant_template_fkey" FOREIGN KEY ("tenantId", "surveyTemplateId") REFERENCES "SurveyTemplate"("tenantId", "id") ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT "SurveyTemplateVersion_tenant_creator_fkey" FOREIGN KEY ("tenantId", "createdBy") REFERENCES "User"("tenantId", "id") ON DELETE RESTRICT ON UPDATE CASCADE
);

CREATE UNIQUE INDEX "SurveyTemplateVersion_tenantId_id_key" ON "SurveyTemplateVersion"("tenantId", "id");
CREATE UNIQUE INDEX "SurveyTemplateVersion_template_version_key" ON "SurveyTemplateVersion"("surveyTemplateId", "versionNumber");

CREATE TABLE "SurveySection" (
  "id" UUID NOT NULL,
  "tenantId" UUID NOT NULL,
  "templateVersionId" UUID NOT NULL,
  "orderIndex" INTEGER NOT NULL,
  "titleI18n" JSONB NOT NULL,
  "descriptionI18n" JSONB NOT NULL DEFAULT '{}',
  CONSTRAINT "SurveySection_pkey" PRIMARY KEY ("id"),
  CONSTRAINT "SurveySection_tenantId_fkey" FOREIGN KEY ("tenantId") REFERENCES "Tenant"("id") ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT "SurveySection_tenant_version_fkey" FOREIGN KEY ("tenantId", "templateVersionId") REFERENCES "SurveyTemplateVersion"("tenantId", "id") ON DELETE CASCADE ON UPDATE CASCADE
);

CREATE UNIQUE INDEX "SurveySection_tenantId_id_key" ON "SurveySection"("tenantId", "id");
CREATE UNIQUE INDEX "SurveySection_version_order_key" ON "SurveySection"("templateVersionId", "orderIndex");

CREATE TABLE "SurveyQuestion" (
  "id" UUID NOT NULL,
  "tenantId" UUID NOT NULL,
  "templateVersionId" UUID NOT NULL,
  "sectionId" UUID,
  "questionKey" TEXT NOT NULL,
  "questionType" "QuestionType" NOT NULL,
  "promptI18n" JSONB NOT NULL,
  "helpTextI18n" JSONB NOT NULL DEFAULT '{}',
  "isRequired" BOOLEAN NOT NULL DEFAULT false,
  "orderIndex" INTEGER NOT NULL,
  "config" JSONB NOT NULL DEFAULT '{}',
  CONSTRAINT "SurveyQuestion_pkey" PRIMARY KEY ("id"),
  CONSTRAINT "SurveyQuestion_tenantId_fkey" FOREIGN KEY ("tenantId") REFERENCES "Tenant"("id") ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT "SurveyQuestion_tenant_version_fkey" FOREIGN KEY ("tenantId", "templateVersionId") REFERENCES "SurveyTemplateVersion"("tenantId", "id") ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT "SurveyQuestion_tenant_section_fkey" FOREIGN KEY ("tenantId", "sectionId") REFERENCES "SurveySection"("tenantId", "id") ON DELETE RESTRICT ON UPDATE CASCADE
);

CREATE UNIQUE INDEX "SurveyQuestion_tenantId_id_key" ON "SurveyQuestion"("tenantId", "id");
CREATE UNIQUE INDEX "SurveyQuestion_version_question_key" ON "SurveyQuestion"("templateVersionId", "questionKey");
CREATE UNIQUE INDEX "SurveyQuestion_version_order_key" ON "SurveyQuestion"("templateVersionId", "orderIndex");

CREATE TABLE "QuestionOption" (
  "id" UUID NOT NULL,
  "tenantId" UUID NOT NULL,
  "questionId" UUID NOT NULL,
  "optionKey" TEXT NOT NULL,
  "labelI18n" JSONB NOT NULL,
  "value" TEXT NOT NULL,
  "orderIndex" INTEGER NOT NULL,
  CONSTRAINT "QuestionOption_pkey" PRIMARY KEY ("id"),
  CONSTRAINT "QuestionOption_tenantId_fkey" FOREIGN KEY ("tenantId") REFERENCES "Tenant"("id") ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT "QuestionOption_tenant_question_fkey" FOREIGN KEY ("tenantId", "questionId") REFERENCES "SurveyQuestion"("tenantId", "id") ON DELETE CASCADE ON UPDATE CASCADE
);

CREATE UNIQUE INDEX "QuestionOption_tenantId_id_key" ON "QuestionOption"("tenantId", "id");
CREATE UNIQUE INDEX "QuestionOption_question_option_key" ON "QuestionOption"("questionId", "optionKey");
CREATE UNIQUE INDEX "QuestionOption_question_order_key" ON "QuestionOption"("questionId", "orderIndex");

CREATE TABLE "QuestionCondition" (
  "id" UUID NOT NULL,
  "tenantId" UUID NOT NULL,
  "questionId" UUID NOT NULL,
  "sourceQuestionId" UUID NOT NULL,
  "operator" TEXT NOT NULL,
  "expectedValue" JSONB NOT NULL,
  CONSTRAINT "QuestionCondition_pkey" PRIMARY KEY ("id"),
  CONSTRAINT "QuestionCondition_tenantId_fkey" FOREIGN KEY ("tenantId") REFERENCES "Tenant"("id") ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT "QuestionCondition_target_question_fkey" FOREIGN KEY ("tenantId", "questionId") REFERENCES "SurveyQuestion"("tenantId", "id") ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT "QuestionCondition_source_question_fkey" FOREIGN KEY ("tenantId", "sourceQuestionId") REFERENCES "SurveyQuestion"("tenantId", "id") ON DELETE CASCADE ON UPDATE CASCADE
);

CREATE UNIQUE INDEX "QuestionCondition_tenantId_id_key" ON "QuestionCondition"("tenantId", "id");

CREATE TABLE "SurveyVisibilityPolicy" (
  "id" UUID NOT NULL,
  "tenantId" UUID NOT NULL,
  "surveyTemplateId" UUID NOT NULL,
  "managerCanViewIndividualAnswers" BOOLEAN NOT NULL DEFAULT false,
  "hrCanViewIndividualAnswers" BOOLEAN NOT NULL DEFAULT true,
  "employeeCanViewOwnHistory" BOOLEAN NOT NULL DEFAULT false,
  "anonymityMode" TEXT NOT NULL DEFAULT 'named',
  "changedBy" UUID NOT NULL,
  "createdAt" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
  "updatedAt" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT "SurveyVisibilityPolicy_pkey" PRIMARY KEY ("id"),
  CONSTRAINT "SurveyVisibilityPolicy_tenantId_fkey" FOREIGN KEY ("tenantId") REFERENCES "Tenant"("id") ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT "SurveyVisibilityPolicy_tenant_template_fkey" FOREIGN KEY ("tenantId", "surveyTemplateId") REFERENCES "SurveyTemplate"("tenantId", "id") ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT "SurveyVisibilityPolicy_tenant_changer_fkey" FOREIGN KEY ("tenantId", "changedBy") REFERENCES "User"("tenantId", "id") ON DELETE RESTRICT ON UPDATE CASCADE
);

CREATE UNIQUE INDEX "SurveyVisibilityPolicy_tenantId_id_key" ON "SurveyVisibilityPolicy"("tenantId", "id");
CREATE UNIQUE INDEX "SurveyVisibilityPolicy_tenant_template_key" ON "SurveyVisibilityPolicy"("tenantId", "surveyTemplateId");

CREATE TABLE "SurveyCampaign" (
  "id" UUID NOT NULL,
  "tenantId" UUID NOT NULL,
  "templateVersionId" UUID NOT NULL,
  "name" TEXT NOT NULL,
  "campaignType" "CampaignType" NOT NULL,
  "triggerConfig" JSONB NOT NULL DEFAULT '{}',
  "audienceConfig" JSONB NOT NULL DEFAULT '{}',
  "visibilityPolicyId" UUID,
  "managerCanViewIndividualAnswersSnapshot" BOOLEAN,
  "hrCanViewIndividualAnswersSnapshot" BOOLEAN,
  "employeeCanViewOwnHistorySnapshot" BOOLEAN,
  "anonymityModeSnapshot" TEXT,
  "policySnapshottedAt" TIMESTAMPTZ,
  "startAt" TIMESTAMPTZ,
  "endAt" TIMESTAMPTZ,
  "status" "CampaignStatus" NOT NULL DEFAULT 'draft',
  "createdBy" UUID NOT NULL,
  "createdAt" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
  "updatedAt" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT "SurveyCampaign_pkey" PRIMARY KEY ("id"),
  CONSTRAINT "SurveyCampaign_tenantId_fkey" FOREIGN KEY ("tenantId") REFERENCES "Tenant"("id") ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT "SurveyCampaign_tenant_template_version_fkey" FOREIGN KEY ("tenantId", "templateVersionId") REFERENCES "SurveyTemplateVersion"("tenantId", "id") ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT "SurveyCampaign_tenant_visibility_policy_fkey" FOREIGN KEY ("tenantId", "visibilityPolicyId") REFERENCES "SurveyVisibilityPolicy"("tenantId", "id") ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT "SurveyCampaign_tenant_creator_fkey" FOREIGN KEY ("tenantId", "createdBy") REFERENCES "User"("tenantId", "id") ON DELETE RESTRICT ON UPDATE CASCADE
);

CREATE UNIQUE INDEX "SurveyCampaign_tenantId_id_key" ON "SurveyCampaign"("tenantId", "id");
CREATE INDEX "SurveyCampaign_tenant_status_idx" ON "SurveyCampaign"("tenantId", "status");

CREATE TABLE "SurveyRecipient" (
  "id" UUID NOT NULL,
  "tenantId" UUID NOT NULL,
  "campaignId" UUID NOT NULL,
  "userId" UUID NOT NULL,
  "occurrenceKey" TEXT,
  "status" "RecipientStatus" NOT NULL DEFAULT 'pending',
  "dueAt" TIMESTAMPTZ,
  "reminderCount" INTEGER NOT NULL DEFAULT 0,
  "snapshotDepartmentId" UUID,
  "snapshotDepartmentName" TEXT,
  "snapshotTeamId" UUID,
  "snapshotTeamName" TEXT,
  "snapshotManagerUserId" UUID,
  "snapshotManagerDisplayName" TEXT,
  "createdAt" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT "SurveyRecipient_pkey" PRIMARY KEY ("id"),
  CONSTRAINT "SurveyRecipient_tenantId_fkey" FOREIGN KEY ("tenantId") REFERENCES "Tenant"("id") ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT "SurveyRecipient_tenant_campaign_fkey" FOREIGN KEY ("tenantId", "campaignId") REFERENCES "SurveyCampaign"("tenantId", "id") ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT "SurveyRecipient_tenant_user_fkey" FOREIGN KEY ("tenantId", "userId") REFERENCES "User"("tenantId", "id") ON DELETE CASCADE ON UPDATE CASCADE
);

CREATE UNIQUE INDEX "SurveyRecipient_tenantId_id_key" ON "SurveyRecipient"("tenantId", "id");
CREATE UNIQUE INDEX "SurveyRecipient_occurrence_key" ON "SurveyRecipient"("tenantId", "campaignId", "userId", "occurrenceKey");

CREATE TABLE "CampaignRun" (
  "id" UUID NOT NULL,
  "tenantId" UUID NOT NULL,
  "campaignId" UUID NOT NULL,
  "executedAt" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
  "runType" TEXT NOT NULL,
  "resultSummary" JSONB NOT NULL DEFAULT '{}',
  CONSTRAINT "CampaignRun_pkey" PRIMARY KEY ("id"),
  CONSTRAINT "CampaignRun_tenantId_fkey" FOREIGN KEY ("tenantId") REFERENCES "Tenant"("id") ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT "CampaignRun_tenant_campaign_fkey" FOREIGN KEY ("tenantId", "campaignId") REFERENCES "SurveyCampaign"("tenantId", "id") ON DELETE CASCADE ON UPDATE CASCADE
);

CREATE UNIQUE INDEX "CampaignRun_tenantId_id_key" ON "CampaignRun"("tenantId", "id");

CREATE TABLE "SurveyInstance" (
  "id" UUID NOT NULL,
  "tenantId" UUID NOT NULL,
  "campaignId" UUID NOT NULL,
  "recipientId" UUID NOT NULL,
  "userId" UUID NOT NULL,
  "templateVersionId" UUID NOT NULL,
  "status" "SurveyInstanceStatus" NOT NULL DEFAULT 'not_started',
  "startedAt" TIMESTAMPTZ,
  "submittedAt" TIMESTAMPTZ,
  "immutableLockedAt" TIMESTAMPTZ,
  "dueAt" TIMESTAMPTZ,
  "locale" "Locale" NOT NULL DEFAULT 'ru',
  "snapshotDepartmentId" UUID,
  "snapshotDepartmentName" TEXT,
  "snapshotTeamId" UUID,
  "snapshotTeamName" TEXT,
  "snapshotManagerUserId" UUID,
  "snapshotManagerDisplayName" TEXT,
  "createdAt" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT "SurveyInstance_pkey" PRIMARY KEY ("id"),
  CONSTRAINT "SurveyInstance_tenantId_fkey" FOREIGN KEY ("tenantId") REFERENCES "Tenant"("id") ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT "SurveyInstance_tenant_campaign_fkey" FOREIGN KEY ("tenantId", "campaignId") REFERENCES "SurveyCampaign"("tenantId", "id") ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT "SurveyInstance_tenant_recipient_fkey" FOREIGN KEY ("tenantId", "recipientId") REFERENCES "SurveyRecipient"("tenantId", "id") ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT "SurveyInstance_tenant_user_fkey" FOREIGN KEY ("tenantId", "userId") REFERENCES "User"("tenantId", "id") ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT "SurveyInstance_tenant_template_version_fkey" FOREIGN KEY ("tenantId", "templateVersionId") REFERENCES "SurveyTemplateVersion"("tenantId", "id") ON DELETE RESTRICT ON UPDATE CASCADE
);

CREATE UNIQUE INDEX "SurveyInstance_tenantId_id_key" ON "SurveyInstance"("tenantId", "id");
CREATE INDEX "SurveyInstance_user_status_idx" ON "SurveyInstance"("tenantId", "userId", "status");

CREATE TABLE "SurveyAnswer" (
  "id" UUID NOT NULL,
  "tenantId" UUID NOT NULL,
  "surveyInstanceId" UUID NOT NULL,
  "questionId" UUID NOT NULL,
  "answerType" TEXT NOT NULL,
  "answerValue" JSONB NOT NULL,
  "createdAt" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
  "updatedAt" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT "SurveyAnswer_pkey" PRIMARY KEY ("id"),
  CONSTRAINT "SurveyAnswer_tenantId_fkey" FOREIGN KEY ("tenantId") REFERENCES "Tenant"("id") ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT "SurveyAnswer_tenant_instance_fkey" FOREIGN KEY ("tenantId", "surveyInstanceId") REFERENCES "SurveyInstance"("tenantId", "id") ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT "SurveyAnswer_tenant_question_fkey" FOREIGN KEY ("tenantId", "questionId") REFERENCES "SurveyQuestion"("tenantId", "id") ON DELETE RESTRICT ON UPDATE CASCADE
);

CREATE UNIQUE INDEX "SurveyAnswer_tenantId_id_key" ON "SurveyAnswer"("tenantId", "id");
CREATE UNIQUE INDEX "SurveyAnswer_instance_question_key" ON "SurveyAnswer"("surveyInstanceId", "questionId");
CREATE INDEX "SurveyAnswer_instance_idx" ON "SurveyAnswer"("surveyInstanceId");

CREATE TABLE "SurveyDraft" (
  "id" UUID NOT NULL,
  "tenantId" UUID NOT NULL,
  "surveyInstanceId" UUID NOT NULL,
  "draftPayload" JSONB NOT NULL,
  "savedAt" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT "SurveyDraft_pkey" PRIMARY KEY ("id"),
  CONSTRAINT "SurveyDraft_tenantId_fkey" FOREIGN KEY ("tenantId") REFERENCES "Tenant"("id") ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT "SurveyDraft_tenant_instance_fkey" FOREIGN KEY ("tenantId", "surveyInstanceId") REFERENCES "SurveyInstance"("tenantId", "id") ON DELETE CASCADE ON UPDATE CASCADE
);

CREATE UNIQUE INDEX "SurveyDraft_tenantId_id_key" ON "SurveyDraft"("tenantId", "id");
CREATE UNIQUE INDEX "SurveyDraft_tenant_instance_key" ON "SurveyDraft"("tenantId", "surveyInstanceId");

CREATE TABLE "NotificationEvent" (
  "id" UUID NOT NULL,
  "tenantId" UUID NOT NULL,
  "recipientUserId" UUID NOT NULL,
  "campaignId" UUID,
  "surveyInstanceId" UUID,
  "channel" "NotificationChannel" NOT NULL,
  "eventType" "NotificationEventType" NOT NULL,
  "payload" JSONB NOT NULL,
  "status" "NotificationStatus" NOT NULL DEFAULT 'queued',
  "createdAt" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
  "sentAt" TIMESTAMPTZ,
  CONSTRAINT "NotificationEvent_pkey" PRIMARY KEY ("id"),
  CONSTRAINT "NotificationEvent_tenantId_fkey" FOREIGN KEY ("tenantId") REFERENCES "Tenant"("id") ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT "NotificationEvent_tenant_user_fkey" FOREIGN KEY ("tenantId", "recipientUserId") REFERENCES "User"("tenantId", "id") ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT "NotificationEvent_tenant_campaign_fkey" FOREIGN KEY ("tenantId", "campaignId") REFERENCES "SurveyCampaign"("tenantId", "id") ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT "NotificationEvent_tenant_instance_fkey" FOREIGN KEY ("tenantId", "surveyInstanceId") REFERENCES "SurveyInstance"("tenantId", "id") ON DELETE RESTRICT ON UPDATE CASCADE
);

CREATE UNIQUE INDEX "NotificationEvent_tenantId_id_key" ON "NotificationEvent"("tenantId", "id");

CREATE TABLE "DeliveryLog" (
  "id" UUID NOT NULL,
  "tenantId" UUID NOT NULL,
  "notificationEventId" UUID NOT NULL,
  "providerResponse" JSONB NOT NULL DEFAULT '{}',
  "errorCode" TEXT,
  "createdAt" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT "DeliveryLog_pkey" PRIMARY KEY ("id"),
  CONSTRAINT "DeliveryLog_tenantId_fkey" FOREIGN KEY ("tenantId") REFERENCES "Tenant"("id") ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT "DeliveryLog_tenant_event_fkey" FOREIGN KEY ("tenantId", "notificationEventId") REFERENCES "NotificationEvent"("tenantId", "id") ON DELETE CASCADE ON UPDATE CASCADE
);

CREATE UNIQUE INDEX "DeliveryLog_tenantId_id_key" ON "DeliveryLog"("tenantId", "id");

CREATE TABLE "RuleDefinition" (
  "id" UUID NOT NULL,
  "tenantId" UUID NOT NULL,
  "name" TEXT NOT NULL,
  "ruleType" "RiskFlagType" NOT NULL,
  "config" JSONB NOT NULL,
  "isActive" BOOLEAN NOT NULL DEFAULT true,
  "createdAt" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT "RuleDefinition_pkey" PRIMARY KEY ("id"),
  CONSTRAINT "RuleDefinition_tenantId_fkey" FOREIGN KEY ("tenantId") REFERENCES "Tenant"("id") ON DELETE CASCADE ON UPDATE CASCADE
);

CREATE UNIQUE INDEX "RuleDefinition_tenantId_id_key" ON "RuleDefinition"("tenantId", "id");

CREATE TABLE "RiskFlag" (
  "id" UUID NOT NULL,
  "tenantId" UUID NOT NULL,
  "surveyInstanceId" UUID NOT NULL,
  "userId" UUID NOT NULL,
  "flagType" "RiskFlagType" NOT NULL,
  "flagLevel" "RiskFlagLevel" NOT NULL,
  "reasons" JSONB NOT NULL,
  "createdAt" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT "RiskFlag_pkey" PRIMARY KEY ("id"),
  CONSTRAINT "RiskFlag_tenantId_fkey" FOREIGN KEY ("tenantId") REFERENCES "Tenant"("id") ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT "RiskFlag_tenant_instance_fkey" FOREIGN KEY ("tenantId", "surveyInstanceId") REFERENCES "SurveyInstance"("tenantId", "id") ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT "RiskFlag_tenant_user_fkey" FOREIGN KEY ("tenantId", "userId") REFERENCES "User"("tenantId", "id") ON DELETE CASCADE ON UPDATE CASCADE
);

CREATE UNIQUE INDEX "RiskFlag_tenantId_id_key" ON "RiskFlag"("tenantId", "id");
CREATE INDEX "RiskFlag_user_flag_level_idx" ON "RiskFlag"("tenantId", "userId", "flagType", "flagLevel");

CREATE TABLE "EmployeeResponseSnapshot" (
  "id" UUID NOT NULL,
  "tenantId" UUID NOT NULL,
  "userId" UUID NOT NULL,
  "surveyInstanceId" UUID NOT NULL,
  "campaignId" UUID NOT NULL,
  "submittedAt" TIMESTAMPTZ NOT NULL,
  "numericSummary" JSONB NOT NULL,
  "textSummary" JSONB NOT NULL DEFAULT '{}',
  CONSTRAINT "EmployeeResponseSnapshot_pkey" PRIMARY KEY ("id"),
  CONSTRAINT "EmployeeResponseSnapshot_tenantId_fkey" FOREIGN KEY ("tenantId") REFERENCES "Tenant"("id") ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT "EmployeeResponseSnapshot_tenant_user_fkey" FOREIGN KEY ("tenantId", "userId") REFERENCES "User"("tenantId", "id") ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT "EmployeeResponseSnapshot_tenant_instance_fkey" FOREIGN KEY ("tenantId", "surveyInstanceId") REFERENCES "SurveyInstance"("tenantId", "id") ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT "EmployeeResponseSnapshot_tenant_campaign_fkey" FOREIGN KEY ("tenantId", "campaignId") REFERENCES "SurveyCampaign"("tenantId", "id") ON DELETE CASCADE ON UPDATE CASCADE
);

CREATE UNIQUE INDEX "EmployeeResponseSnapshot_tenantId_id_key" ON "EmployeeResponseSnapshot"("tenantId", "id");

CREATE TABLE "TeamPeriodMetric" (
  "id" UUID NOT NULL,
  "tenantId" UUID NOT NULL,
  "teamId" UUID NOT NULL,
  "periodKey" TEXT NOT NULL,
  "metrics" JSONB NOT NULL,
  "createdAt" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT "TeamPeriodMetric_pkey" PRIMARY KEY ("id"),
  CONSTRAINT "TeamPeriodMetric_tenantId_fkey" FOREIGN KEY ("tenantId") REFERENCES "Tenant"("id") ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT "TeamPeriodMetric_tenant_team_fkey" FOREIGN KEY ("tenantId", "teamId") REFERENCES "Team"("tenantId", "id") ON DELETE CASCADE ON UPDATE CASCADE
);

CREATE UNIQUE INDEX "TeamPeriodMetric_tenantId_id_key" ON "TeamPeriodMetric"("tenantId", "id");
CREATE UNIQUE INDEX "TeamPeriodMetric_tenant_team_period_key" ON "TeamPeriodMetric"("tenantId", "teamId", "periodKey");

CREATE TABLE "AuditLog" (
  "id" UUID NOT NULL,
  "tenantId" UUID NOT NULL,
  "actorUserId" UUID,
  "entityType" TEXT NOT NULL,
  "entityId" UUID,
  "action" TEXT NOT NULL,
  "beforeState" JSONB,
  "afterState" JSONB,
  "createdAt" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT "AuditLog_pkey" PRIMARY KEY ("id"),
  CONSTRAINT "AuditLog_tenantId_fkey" FOREIGN KEY ("tenantId") REFERENCES "Tenant"("id") ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT "AuditLog_tenant_actor_fkey" FOREIGN KEY ("tenantId", "actorUserId") REFERENCES "User"("tenantId", "id") ON DELETE RESTRICT ON UPDATE CASCADE
);

CREATE UNIQUE INDEX "AuditLog_tenantId_id_key" ON "AuditLog"("tenantId", "id");
CREATE INDEX "AuditLog_entity_created_idx" ON "AuditLog"("entityType", "entityId", "createdAt");

CREATE TABLE "AccessLog" (
  "id" UUID NOT NULL,
  "tenantId" UUID NOT NULL,
  "actorUserId" UUID,
  "resourceType" TEXT NOT NULL,
  "resourceId" UUID,
  "accessType" TEXT NOT NULL,
  "createdAt" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT "AccessLog_pkey" PRIMARY KEY ("id"),
  CONSTRAINT "AccessLog_tenantId_fkey" FOREIGN KEY ("tenantId") REFERENCES "Tenant"("id") ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT "AccessLog_tenant_actor_fkey" FOREIGN KEY ("tenantId", "actorUserId") REFERENCES "User"("tenantId", "id") ON DELETE RESTRICT ON UPDATE CASCADE
);

CREATE UNIQUE INDEX "AccessLog_tenantId_id_key" ON "AccessLog"("tenantId", "id");
CREATE INDEX "AccessLog_actor_created_idx" ON "AccessLog"("actorUserId", "createdAt");

CREATE TABLE "AiAnalysisJob" (
  "id" UUID NOT NULL,
  "tenantId" UUID NOT NULL,
  "surveyInstanceId" UUID NOT NULL,
  "status" "AiAnalysisStatus" NOT NULL DEFAULT 'queued',
  "payload" JSONB NOT NULL,
  "createdAt" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT "AiAnalysisJob_pkey" PRIMARY KEY ("id"),
  CONSTRAINT "AiAnalysisJob_tenantId_fkey" FOREIGN KEY ("tenantId") REFERENCES "Tenant"("id") ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT "AiAnalysisJob_tenant_instance_fkey" FOREIGN KEY ("tenantId", "surveyInstanceId") REFERENCES "SurveyInstance"("tenantId", "id") ON DELETE CASCADE ON UPDATE CASCADE
);

CREATE UNIQUE INDEX "AiAnalysisJob_tenantId_id_key" ON "AiAnalysisJob"("tenantId", "id");

CREATE TABLE "AiAnalysisResult" (
  "id" UUID NOT NULL,
  "tenantId" UUID NOT NULL,
  "surveyInstanceId" UUID NOT NULL,
  "aiAnalysisJobId" UUID,
  "modelName" TEXT NOT NULL,
  "modelVersion" TEXT,
  "sentiment" TEXT,
  "burnoutRisk" TEXT,
  "attritionRisk" TEXT,
  "summary" TEXT,
  "recommendations" JSONB NOT NULL DEFAULT '[]',
  "rawResponse" JSONB NOT NULL DEFAULT '{}',
  "createdAt" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT "AiAnalysisResult_pkey" PRIMARY KEY ("id"),
  CONSTRAINT "AiAnalysisResult_tenantId_fkey" FOREIGN KEY ("tenantId") REFERENCES "Tenant"("id") ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT "AiAnalysisResult_tenant_instance_fkey" FOREIGN KEY ("tenantId", "surveyInstanceId") REFERENCES "SurveyInstance"("tenantId", "id") ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT "AiAnalysisResult_tenant_job_fkey" FOREIGN KEY ("tenantId", "aiAnalysisJobId") REFERENCES "AiAnalysisJob"("tenantId", "id") ON DELETE RESTRICT ON UPDATE CASCADE
);

CREATE UNIQUE INDEX "AiAnalysisResult_tenantId_id_key" ON "AiAnalysisResult"("tenantId", "id");

CREATE TABLE "AiModelVersion" (
  "id" UUID NOT NULL,
  "tenantId" UUID NOT NULL,
  "provider" TEXT NOT NULL,
  "modelName" TEXT NOT NULL,
  "modelVersion" TEXT NOT NULL,
  "createdAt" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT "AiModelVersion_pkey" PRIMARY KEY ("id"),
  CONSTRAINT "AiModelVersion_tenantId_fkey" FOREIGN KEY ("tenantId") REFERENCES "Tenant"("id") ON DELETE CASCADE ON UPDATE CASCADE
);

CREATE UNIQUE INDEX "AiModelVersion_tenantId_id_key" ON "AiModelVersion"("tenantId", "id");

CREATE TABLE "AiPromptVersion" (
  "id" UUID NOT NULL,
  "tenantId" UUID NOT NULL,
  "name" TEXT NOT NULL,
  "version" TEXT NOT NULL,
  "promptTemplate" TEXT NOT NULL,
  "createdAt" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT "AiPromptVersion_pkey" PRIMARY KEY ("id"),
  CONSTRAINT "AiPromptVersion_tenantId_fkey" FOREIGN KEY ("tenantId") REFERENCES "Tenant"("id") ON DELETE CASCADE ON UPDATE CASCADE
);

CREATE UNIQUE INDEX "AiPromptVersion_tenantId_id_key" ON "AiPromptVersion"("tenantId", "id");

CREATE TABLE "AiFailure" (
  "id" UUID NOT NULL,
  "tenantId" UUID NOT NULL,
  "aiAnalysisJobId" UUID NOT NULL,
  "errorCode" TEXT NOT NULL,
  "errorMessage" TEXT NOT NULL,
  "createdAt" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT "AiFailure_pkey" PRIMARY KEY ("id"),
  CONSTRAINT "AiFailure_tenantId_fkey" FOREIGN KEY ("tenantId") REFERENCES "Tenant"("id") ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT "AiFailure_tenant_job_fkey" FOREIGN KEY ("tenantId", "aiAnalysisJobId") REFERENCES "AiAnalysisJob"("tenantId", "id") ON DELETE CASCADE ON UPDATE CASCADE
);

CREATE UNIQUE INDEX "AiFailure_tenantId_id_key" ON "AiFailure"("tenantId", "id");
