ALTER TABLE "SurveyRecipient"
ALTER COLUMN "occurrenceKey" SET NOT NULL;

ALTER TABLE "CampaignRun"
ADD COLUMN "occurrenceKey" TEXT;

UPDATE "CampaignRun"
SET "occurrenceKey" = CONCAT('legacy:', "id"::text)
WHERE "occurrenceKey" IS NULL;

ALTER TABLE "CampaignRun"
ALTER COLUMN "occurrenceKey" SET NOT NULL;

CREATE UNIQUE INDEX "CampaignRun_occurrence_key"
ON "CampaignRun"("tenantId", "campaignId", "occurrenceKey");
