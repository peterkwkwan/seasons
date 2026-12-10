export function logClinicEmailStub(payload: {
  to: string;
  subject: string;
  refId: string;
}): void {
  // eslint-disable-next-line no-console
  console.info('[clinic-nav] email stub', payload);
}
