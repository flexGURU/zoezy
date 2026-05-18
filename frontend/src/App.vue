<script setup lang="ts">
import { Button } from "primevue";

function toggleDarkMode() {
  document.documentElement.classList.toggle("my-app-dark");
}
</script>

<template>
  <!-- <Button label="Click Me" size="small" @click="toggleDarkMode"/> -->
  <RouterView />
</template>
