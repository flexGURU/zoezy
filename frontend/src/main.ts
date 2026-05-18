import { createApp } from "vue";
import "./style.css";
import App from "./App.vue";
import PrimeVue from "primevue/config";
import SkyBluePreset from "./preset";
import { router } from "./router";
import { createPinia } from "pinia";

const app = createApp(App);
app.use(router);
app.use(createPinia());
app.use(PrimeVue, {
  theme: {
    preset: SkyBluePreset,
    options: {
      darkModeSelector: ".my-app-dark",
    },
  },
});
app.mount("#app");
