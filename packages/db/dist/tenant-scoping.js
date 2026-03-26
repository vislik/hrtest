"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.assertTenantId = assertTenantId;
function assertTenantId(tenantId, input) {
    if (input.tenantId && input.tenantId !== tenantId) {
        throw new Error("Tenant mismatch detected while preparing a tenant-scoped query.");
    }
    return {
        ...input,
        tenantId
    };
}
//# sourceMappingURL=tenant-scoping.js.map