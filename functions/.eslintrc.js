module.exports = {
  "env": {
    "es6": true,
    "node": true,
  },
  "parserOptions": {
    "ecmaVersion": 2018,
  },
  "extends": [
    "eslint:recommended",
    "google",
  ],
  "rules": {
    "no-restricted-globals": ["error", "name", "length"],
    "prefer-arrow-callback": "error",
    "quotes": ["error", "double", {"allowTemplateLiterals": true}],
    "indent": ["error", 2],
    "max-len": ["error", {"code": 100}],
    "comma-dangle": ["error", "always-multiline"],
    "quote-props": ["error", "always"],
    "eol-last": ["error", "always"],
    "no-trailing-spaces": ["error"],
  },
  "overrides": [
    {
      "files": ["**/*.spec.*"],
      "env": {
        "mocha": true,
      },
      "rules": {},
    },
  ],
  "globals": {},
};
