import js from "@eslint/js";
import tseslint from "typescript-eslint";

export default tseslint.config(
  {ignores: ["lib/**", "node_modules/**"]},
  js.configs.recommended,
  ...tseslint.configs.recommended,
  {
    // Tests run on Node directly.
    files: ["test/**/*.mjs"],
    languageOptions: {globals: {process: "readonly", fetch: "readonly"}},
  },
);
