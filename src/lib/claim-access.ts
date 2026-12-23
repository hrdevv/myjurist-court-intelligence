export function isReviewRole(role: string): boolean {
  return role === "lawyer" || role === "paralegal" || role === "reviewer";
}