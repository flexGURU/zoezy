import { definePreset } from "@primeuix/themes";
import Aura from "@primeuix/themes/aura";

const TealPreset = definePreset(Aura, {
  semantic: {
    primary: {
      50: "#e6fbf8",
      100: "#bff3ec",
      200: "#8ae9dd",
      300: "#55decf",
      400: "#2bd3c1",
      500: "#00A693",
      600: "#008f7e",
      700: "#007366",
      800: "#00584f",
      900: "#003d36",
      950: "#002824",
    },
  },
});

export default TealPreset;