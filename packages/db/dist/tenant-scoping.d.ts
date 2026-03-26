export interface TenantScopedInput {
    tenantId: string;
}
export declare function assertTenantId<TInput extends Partial<TenantScopedInput>>(tenantId: string, input: TInput): TInput & TenantScopedInput;
