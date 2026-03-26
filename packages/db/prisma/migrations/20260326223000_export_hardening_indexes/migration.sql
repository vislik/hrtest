CREATE INDEX "SurveyInstance_tenantId_status_submittedAt_idx"
ON "SurveyInstance"("tenantId", "status", "submittedAt");

CREATE INDEX "SurveyInstance_tenantId_campaignId_submittedAt_idx"
ON "SurveyInstance"("tenantId", "campaignId", "submittedAt");

CREATE INDEX "SurveyInstance_tenantId_snapshotManagerUserId_submittedAt_idx"
ON "SurveyInstance"("tenantId", "snapshotManagerUserId", "submittedAt");

CREATE INDEX "SurveyInstance_tenantId_snapshotTeamId_submittedAt_idx"
ON "SurveyInstance"("tenantId", "snapshotTeamId", "submittedAt");

CREATE INDEX "SurveyInstance_tenantId_snapshotDepartmentId_submittedAt_idx"
ON "SurveyInstance"("tenantId", "snapshotDepartmentId", "submittedAt");

CREATE INDEX "AuditLog_tenantId_createdAt_idx"
ON "AuditLog"("tenantId", "createdAt");

CREATE INDEX "AccessLog_tenantId_createdAt_idx"
ON "AccessLog"("tenantId", "createdAt");
