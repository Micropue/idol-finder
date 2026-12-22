<script setup lang="ts">
const backgroundImage = 'https://image.tmdb.org/t/p/original/tXNt66khUBZcusc22INKCeGRr4l.jpg'

useSeoMeta({
  title: 'Idol Finder',
  description: 'Idol Finder 项目骨架',
})
</script>

<template>
  <div class="relative min-h-screen">
    <div
      class="pointer-events-none fixed inset-0 z-0 bg-cover bg-center bg-no-repeat"
      :style="{ backgroundImage: `url('${backgroundImage}')` }"
      aria-hidden="true"
    />
    <div
      class="pointer-events-none fixed inset-0 z-0 bg-gradient-to-b from-black/30 via-black/45 to-black/90"
      aria-hidden="true"
    />

    <main class="relative z-10 grid min-h-screen place-items-center px-6 text-default">
      <section class="max-w-xl text-center">
        <UBadge color="neutral" variant="subtle" size="lg" class="mb-5">
          Nuxt 4 · Nuxt UI · Javalin
        </UBadge>
        <h1 class="text-4xl font-semibold tracking-[-0.04em] sm:text-6xl">
          Idol Finder
        </h1>
        <p class="mt-4 text-base text-muted">
          项目骨架已就绪。
        </p>
      </section>
    </main>
  </div>
</template>
