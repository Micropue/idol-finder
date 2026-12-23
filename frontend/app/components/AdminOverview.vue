<script setup lang="ts">
import type { AdminOverview, AdminSectionKey } from '~/types/admin'
import {
  ADMIN_ACTION_LABELS,
  formatAdminDateTime,
} from '~/utils/admin'

defineProps<{
  overview: AdminOverview
}>()

const emit = defineEmits<{
  navigate: [section: AdminSectionKey]
}>()

</script>

<template>
  <div class="admin-overview">
    <div class="admin-overview__stats">
      <button type="button" class="stat-card" @click="emit('navigate', 'works')">
        <span class="stat-card__label">电影</span>
        <strong class="stat-card__value">{{ overview.movies }}</strong>
      </button>
      <button type="button" class="stat-card" @click="emit('navigate', 'works')">
        <span class="stat-card__label">电视剧</span>
        <strong class="stat-card__value">{{ overview.tvSeries }}</strong>
      </button>
      <button type="button" class="stat-card" @click="emit('navigate', 'works')">
        <span class="stat-card__label">综艺</span>
        <strong class="stat-card__value">{{ overview.varietyShows }}</strong>
      </button>
      <button type="button" class="stat-card" @click="emit('navigate', 'works')">
        <span class="stat-card__label">歌曲</span>
        <strong class="stat-card__value">{{ overview.songs }}</strong>
      </button>
      <button type="button" class="stat-card" @click="emit('navigate', 'actors')">
        <span class="stat-card__label">演员与明星</span>
        <strong class="stat-card__value">{{ overview.actors }}</strong>
      </button>
      <button type="button" class="stat-card" @click="emit('navigate', 'characters')">
        <span class="stat-card__label">角色</span>
        <strong class="stat-card__value">{{ overview.characters }}</strong>
      </button>
      <button type="button" class="stat-card" @click="emit('navigate', 'genres')">
        <span class="stat-card__label">类型</span>
        <strong class="stat-card__value">{{ overview.genres }}</strong>
      </button>
      <button type="button" class="stat-card" @click="emit('navigate', 'featured')">
        <span class="stat-card__label">首页精选</span>
        <strong class="stat-card__value">{{ overview.featuredSlots }}<small>/ 5</small></strong>
      </button>
    </div>

    <section class="overview-section">
      <div class="overview-section__head">
        <h2>内容概况</h2>
        <div class="overview-section__actions">
          <UButton
            label="管理作品"
            size="md"
            color="neutral"
            variant="outline"
            @click="emit('navigate', 'works')"
          />
          <UButton
            label="首页轮播"
            size="md"
            color="neutral"
            variant="outline"
            @click="emit('navigate', 'featured')"
          />
        </div>
      </div>

      <div class="overview-facts">
        <div class="overview-fact">
          <span>其他作品</span>
          <strong>{{ overview.otherWorks }}</strong>
        </div>
        <div class="overview-fact">
          <span>有效渠道条目</span>
          <strong>{{ overview.viewingSources }}</strong>
        </div>
        <div class="overview-fact">
          <span>缺少竖版海报</span>
          <strong :class="{ 'is-warning': overview.missingPoster > 0 }">
            {{ overview.missingPoster }}
          </strong>
        </div>
        <div class="overview-fact">
          <span>缺少横版背景</span>
          <strong :class="{ 'is-warning': overview.missingBackdrop > 0 }">
            {{ overview.missingBackdrop }}
          </strong>
        </div>
      </div>
    </section>

    <section class="overview-section">
      <div class="overview-section__head">
        <h2>最近操作</h2>
        <UButton
          label="全部日志"
          size="md"
          color="neutral"
          variant="ghost"
          @click="emit('navigate', 'logs')"
        />
      </div>

      <div v-if="overview.recentLogs.length" class="recent-log-list">
        <article
          v-for="log in overview.recentLogs"
          :key="log.id"
          class="recent-log"
        >
          <div class="recent-log__main">
            <span class="recent-log__action">
              {{ ADMIN_ACTION_LABELS[log.action] ?? log.action }}
            </span>
            <span class="recent-log__summary">
              {{ log.summary || `${log.entityType} ${log.entityId ?? ''}` }}
            </span>
          </div>
          <div class="recent-log__meta">
            <span>{{ log.operatorUsername }}</span>
            <span>{{ formatAdminDateTime(log.createdAt) }}</span>
          </div>
        </article>
      </div>
      <p v-else class="empty-text">
        暂无操作记录
      </p>
    </section>
  </div>
</template>

<style scoped>
.admin-overview {
  display: grid;
  gap: 22px;
}

.admin-overview__stats {
  display: grid;
  grid-template-columns: repeat(4, minmax(0, 1fr));
  gap: 12px;
}

.stat-card {
  display: flex;
  min-height: 112px;
  flex-direction: column;
  align-items: flex-start;
  justify-content: space-between;
  padding: 18px;
  border: 1px solid #202020;
  border-radius: 12px;
  background: #080808;
  color: #fff;
  text-align: left;
  transition: border-color 160ms ease, background 160ms ease;
  cursor: pointer;
}

.stat-card:hover {
  border-color: #383838;
  background: #0c0c0c;
}

.stat-card:focus-visible {
  outline: 2px solid #fff;
  outline-offset: 2px;
}

.stat-card__label {
  color: #8c8c8c;
  font-size: 12px;
}

.stat-card__value {
  font-size: 32px;
  font-variant-numeric: tabular-nums;
  font-weight: 650;
  letter-spacing: -0.045em;
  line-height: 1;
}

.stat-card__value small {
  margin-left: 4px;
  color: #777;
  font-size: 14px;
  font-weight: 500;
  letter-spacing: 0;
}

.overview-section {
  overflow: hidden;
  border: 1px solid #1e1e1e;
  border-radius: 12px;
  background: #070707;
}

.overview-section__head {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 12px;
  padding: 16px 18px;
  border-bottom: 1px solid #1b1b1b;
}

.overview-section__head h2 {
  margin: 0;
  color: #f5f5f5;
  font-size: 15px;
  font-weight: 600;
}

.overview-section__actions {
  display: flex;
  gap: 8px;
}

.overview-facts {
  display: grid;
  grid-template-columns: repeat(4, minmax(0, 1fr));
}

.overview-fact {
  display: grid;
  gap: 8px;
  padding: 18px;
  border-right: 1px solid #181818;
}

.overview-fact:last-child {
  border-right: 0;
}

.overview-fact span {
  color: #858585;
  font-size: 12px;
}

.overview-fact strong {
  color: #f2f2f2;
  font-size: 22px;
  font-variant-numeric: tabular-nums;
  font-weight: 600;
}

.overview-fact strong.is-warning {
  color: #fbbf24;
}

.recent-log {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 18px;
  padding: 13px 18px;
  border-bottom: 1px solid #161616;
}

.recent-log:last-child {
  border-bottom: 0;
}

.recent-log__main {
  display: flex;
  min-width: 0;
  align-items: center;
  gap: 10px;
}

.recent-log__action {
  flex: none;
  padding: 3px 8px;
  border: 1px solid #2e2e2e;
  border-radius: 999px;
  color: #d4d4d4;
  font-size: 11px;
}

.recent-log__summary {
  overflow: hidden;
  color: #d4d4d4;
  font-size: 13px;
  text-overflow: ellipsis;
  white-space: nowrap;
}

.recent-log__meta {
  display: flex;
  flex: none;
  gap: 12px;
  color: #777;
  font-size: 12px;
  font-variant-numeric: tabular-nums;
}

.empty-text {
  margin: 0;
  padding: 28px 18px;
  color: #777;
  font-size: 13px;
  text-align: center;
}

@media (max-width: 980px) {
  .admin-overview__stats {
    grid-template-columns: repeat(2, minmax(0, 1fr));
  }

  .overview-facts {
    grid-template-columns: repeat(2, minmax(0, 1fr));
  }

  .overview-fact:nth-child(2) {
    border-right: 0;
  }

  .overview-fact:nth-child(-n + 2) {
    border-bottom: 1px solid #181818;
  }
}

@media (max-width: 560px) {
  .recent-log {
    align-items: flex-start;
    flex-direction: column;
    gap: 8px;
  }

  .recent-log__meta {
    padding-left: 0;
  }
}
</style>
