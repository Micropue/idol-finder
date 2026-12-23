<script setup lang="ts">
const route = useRoute()
const isAdminRoute = computed(() =>
  route.path === '/dashboard' || route.path.startsWith('/dashboard/'),
)
</script>

<template>
  <UApp>
    <NuxtRouteAnnouncer />
    <NuxtLoadingIndicator color="#ffffff" :height="2" :throttle="120" />
    <SiteNavbar v-if="!isAdminRoute" />
    <NuxtPage />
  </UApp>
</template>
