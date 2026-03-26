CREATE INDEX "RuleDefinition_tenant_rule_active_idx"
  ON "RuleDefinition"("tenantId", "ruleType", "isActive");

CREATE INDEX "RiskFlag_tenant_instance_created_idx"
  ON "RiskFlag"("tenantId", "surveyInstanceId", "createdAt");

CREATE INDEX "RiskFlag_tenant_type_level_created_idx"
  ON "RiskFlag"("tenantId", "flagType", "flagLevel", "createdAt");

CREATE UNIQUE INDEX "EmployeeResponseSnapshot_tenant_instance_key"
  ON "EmployeeResponseSnapshot"("tenantId", "surveyInstanceId");

CREATE INDEX "EmployeeResponseSnapshot_tenant_submitted_idx"
  ON "EmployeeResponseSnapshot"("tenantId", "submittedAt");

CREATE INDEX "EmployeeResponseSnapshot_tenant_campaign_submitted_idx"
  ON "EmployeeResponseSnapshot"("tenantId", "campaignId", "submittedAt");

CREATE INDEX "EmployeeResponseSnapshot_tenant_user_submitted_idx"
  ON "EmployeeResponseSnapshot"("tenantId", "userId", "submittedAt");

CREATE INDEX "TeamPeriodMetric_tenant_period_idx"
  ON "TeamPeriodMetric"("tenantId", "periodKey");
