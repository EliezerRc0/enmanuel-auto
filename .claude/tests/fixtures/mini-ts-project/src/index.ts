import { foo } from "./lib/foo";
import bar from "bar-package";
import baz from "@scope/baz";

export function main() {
  return foo() + bar();
}
