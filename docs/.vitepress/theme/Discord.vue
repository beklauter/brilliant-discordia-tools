<script setup>
import { withBase } from 'vitepress'
defineProps({ modal: String })
</script>

<template>
  <figure class="discord" :class="{ modal }" role="img" :aria-label="modal ? 'The modal in Discord' : 'The message in Discord'">
    <template v-if="modal">
      <div class="head">{{ modal }}</div>
      <slot />
      <div class="actions"><span class="btn secondary">Cancel</span><span class="btn">Submit</span></div>
    </template>
    <template v-else>
      <img class="avatar" :src="withBase('/logo.png')" alt="" />
      <div class="message">
        <div class="name">Your bot <span>APP</span></div>
        <slot />
      </div>
    </template>
  </figure>
</template>

<style>
.discord { display: flex; gap: 14px; margin: 16px 0; padding: 18px; border: 1px solid var(--vp-c-divider); border-radius: 8px; background: #313338; color: #dbdee1; font-size: 15px; line-height: 1.4; }
.discord .avatar { width: 40px; height: 40px; border-radius: 50%; flex: none; }
.discord .message { flex: 1; min-width: 0; }
.discord .name { margin-bottom: 4px; color: #f2f3f5; font-weight: 600; }
.discord .name span { margin-left: 4px; padding: 1px 5px; border-radius: 4px; background: #5865f2; color: #fff; font-size: 10px; font-weight: 600; vertical-align: 2px; }

.discord .box { display: grid; gap: 8px; max-width: 480px; padding: 14px 16px; border: 1px solid #46484f; border-left: 4px solid var(--bar, #46484f); border-radius: 8px; background: #2b2d31; }
.discord .title { color: #f2f3f5; font-size: 21px; font-weight: 700; }
.discord hr { width: 100%; margin: 4px 0; border: 0; border-top: 1px solid #4e5058; }
.discord hr.large { margin: 14px 0; }
.discord .gap { height: 20px; }
.discord .side { display: flex; align-items: center; justify-content: space-between; gap: 12px; }

.discord .btns { display: flex; flex-wrap: wrap; gap: 8px; }
.discord .btn { padding: 6px 14px; border-radius: 8px; background: #5865f2; color: #fff; font-size: 14px; font-weight: 500; white-space: nowrap; }
.discord .btn.secondary { background: #4e5058; }
.discord .btn.success { background: #248046; }
.discord .btn.danger { background: #da373c; }
.discord .btn.off { opacity: .5; }
.discord .menu { display: flex; justify-content: space-between; max-width: 400px; padding: 9px 12px; border: 1px solid #46484f; border-radius: 8px; background: #1e1f22; color: #b5bac1; font-size: 14px; }
.discord .menu::after { content: "⌄"; }
.discord .img { display: grid; place-items: center; height: 120px; border-radius: 8px; background: #404249; color: #b5bac1; font-size: 13px; }
.discord .img.small { width: 72px; height: 72px; flex: none; }
.discord .file { max-width: 400px; padding: 12px; border: 1px solid #46484f; border-radius: 8px; color: #00a8fc; }

.discord.modal { display: grid; gap: 16px; max-width: 440px; }
.discord .head { color: #f2f3f5; font-size: 18px; font-weight: 700; }
.discord .field { display: grid; gap: 6px; font-weight: 600; color: #f2f3f5; }
.discord .field small { color: #b5bac1; font-size: 13px; font-weight: 400; }
.discord .field .menu { max-width: none; font-weight: 400; }
.discord .field .input { min-height: 72px; padding: 9px 12px; border: 1px solid #46484f; border-radius: 8px; background: #1e1f22; color: #b5bac1; font-size: 14px; font-weight: 400; }
.discord .actions { display: flex; justify-content: flex-end; gap: 8px; }
</style>
