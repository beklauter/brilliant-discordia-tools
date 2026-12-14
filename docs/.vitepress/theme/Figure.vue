<template>
  <svg class="runner" viewBox="180 30 240 160" aria-hidden="true">
    <line class="road" x1="180" y1="172.5" x2="420" y2="172.5" />
    <g class="bob">
      <rect class="leg" x="282" y="154" width="10" height="19" rx="3" />
      <rect class="leg back" x="308" y="154" width="10" height="19" rx="3" />
      <g transform="translate(249 62) scale(.2)">
        <circle class="body" cx="254" cy="252" r="240" />
        <g class="eye">
          <path d="M169 98h52q10 0 10 10l-6 181q0 10-10 10h-41q-10 0-10-10l-5-181q0-10 10-10z" />
          <rect x="160" y="334" width="69" height="70" rx="12" />
        </g>
        <g class="eye">
          <path d="M290 98h52q10 0 10 10l-6 181q0 10-10 10h-41q-10 0-10-10l-5-181q0-10 10-10z" />
          <rect x="281" y="334" width="69" height="70" rx="12" />
        </g>
      </g>
    </g>
  </svg>
</template>

<style scoped>
.runner { width: 100%; max-width: 460px; margin: 0 auto; }
.body { fill: #000; stroke: #333; stroke-width: 10; }
.eye { fill: #fff; transform-box: fill-box; transform-origin: 50% 50%; animation: blink 4.2s infinite; }
.leg { fill: var(--vp-c-text-1); transform-box: fill-box; transform-origin: 50% 0; animation: step .36s infinite linear alternate; }
.leg.back { animation-direction: alternate-reverse; }
.road { stroke: var(--vp-c-text-3); stroke-dasharray: 9 4 3 5; animation: road .5s infinite linear; }
.bob { transform-origin: 300px 172px; transform: rotate(4deg); animation: bob .36s infinite ease-in-out; }
@keyframes bob { 50% { transform: rotate(4deg) translateY(-5px); } }
@keyframes step { from { transform: rotate(38deg); } to { transform: rotate(-38deg); } }
@keyframes road { to { stroke-dashoffset: 21; } }
@keyframes blink { 0%, 94%, 100% { transform: none; } 97% { transform: scaleY(.1); } }
@media (prefers-reduced-motion: reduce) { * { animation: none !important; } }
</style>
