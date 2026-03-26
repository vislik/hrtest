export interface TenantScopedInput {
  tenantId: string;
}

export function assertTenantId<TInput extends Partial<TenantScopedInput>>(
  tenantId: string,
  input: TInput
): TInput & TenantScopedInput {
  if (input.tenantId && input.tenantId !== tenantId) {
    throw new Error("Tenant mismatch detected while preparing a tenant-scoped query.");
  }

  return {
    ...input,
    tenantId
  };
}
