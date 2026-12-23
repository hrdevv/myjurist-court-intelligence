import { describe, expect, it } from "vitest";
import { isReviewRole } from "./claim-access";

describe("isReviewRole", () => {
  it.each(["lawyer", "paralegal", "reviewer"]) (
    "allows the %s review role",
    (role) => {
      expect(isReviewRole(role)).toBe(true);
    },
  );

  it.each(["viewer", "member", "admin", ""]) (
    "does not allow the %s role to access review notes",
    (role) => {
      expect(isReviewRole(role)).toBe(false);
    },
  );
});