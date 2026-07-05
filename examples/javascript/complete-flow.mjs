#!/usr/bin/env node

const MODEL_BY_MODE = {
  'text-to-video': 'gemini-omni-flash-text-to-video',
  'image-to-video': 'gemini-omni-flash-image-to-video',
  'reference-to-video': 'gemini-omni-flash-reference-to-video',
  'video-edit': 'gemini-omni-flash-video-edit',
};

const args = process.argv.slice(2);
const prompt = args.shift() || 'A cinematic product video, no dialogue';
const options = {
  mode: 'text-to-video',
  imageUrls: [],
  videoUrls: [],
  duration: '10',
  aspectRatio: '16:9',
  touchpoint: 'first-call',
  dryRun: false,
};

for (let i = 0; i < args.length; i += 1) {
  const arg = args[i];
  if (arg === '--mode') options.mode = args[++i];
  else if (arg === '--image-url') options.imageUrls.push(args[++i]);
  else if (arg === '--video-url') options.videoUrls.push(args[++i]);
  else if (arg === '--duration') options.duration = args[++i];
  else if (arg === '--aspect-ratio') options.aspectRatio = args[++i];
  else if (arg === '--touchpoint') options.touchpoint = args[++i];
  else if (arg === '--dry-run') options.dryRun = true;
  else throw new Error(`Unknown option: ${arg}`);
}

function buildPayload() {
  const model = MODEL_BY_MODE[options.mode];
  if (!model) throw new Error('--mode must be text-to-video, image-to-video, reference-to-video, or video-edit');
  const payload = { model, prompt };
  if (options.mode === 'image-to-video') {
    if (options.imageUrls.length !== 1) throw new Error('image-to-video requires exactly 1 --image-url');
    payload.image_urls = options.imageUrls;
  } else if (options.mode === 'reference-to-video') {
    if (options.imageUrls.length < 1 || options.imageUrls.length > 6) throw new Error('reference-to-video requires 1~6 --image-url values');
    payload.image_urls = options.imageUrls;
  } else if (options.mode === 'video-edit') {
    if (options.videoUrls.length !== 1) throw new Error('video-edit requires exactly 1 --video-url');
    if (options.duration !== '10' || options.aspectRatio !== '16:9') throw new Error('video-edit does not support duration or aspect_ratio');
    payload.video_urls = options.videoUrls;
    return payload;
  }
  payload.duration = options.duration === 'auto' ? 'auto' : Number(options.duration);
  payload.aspect_ratio = options.aspectRatio;
  return payload;
}

const payload = buildPayload();
if (options.dryRun) {
  console.log('DRY_RUN: no API call was made');
  console.log(JSON.stringify(payload, null, 2));
  process.exit(0);
}

const apiKey = process.env.EVOLINK_API_KEY;
if (!apiKey) {
  throw new Error('Set EVOLINK_API_KEY first');
}

const headers = {
  Authorization: `Bearer ${apiKey}`,
  'Content-Type': 'application/json',
  'X-EvoLink-Source': 'skill',
  'X-EvoLink-Skill': 'gemini-omni-flash',
  'X-EvoLink-Package': 'evolink-gemini-omni-flash',
  'X-EvoLink-Campaign': 'gemini-omni-flash',
  'X-EvoLink-Touchpoint': options.touchpoint,
};

const createRes = await fetch('https://api.evolink.ai/v1/videos/generations', {
  method: 'POST',
  headers,
  body: JSON.stringify(payload),
});
if (!createRes.ok) {
  throw new Error(`Create failed ${createRes.status}: ${await createRes.text()}`);
}
const created = await createRes.json();
console.log(`TASK_SUBMITTED: task_id=${created.id} model=${payload.model}`);

for (let attempt = 1; attempt <= 120; attempt += 1) {
  const taskRes = await fetch(`https://api.evolink.ai/v1/tasks/${created.id}`, { headers });
  if (!taskRes.ok) throw new Error(`Poll failed ${taskRes.status}: ${await taskRes.text()}`);
  const task = await taskRes.json();
  if (task.status === 'completed') {
    console.log(JSON.stringify(task, null, 2));
    const result = task.results?.[0] || task.result_url || task.url;
    if (result) console.log(`RESULT_URL=${result}`);
    process.exit(0);
  }
  if (task.status === 'failed') {
    throw new Error(`Task failed: ${JSON.stringify(task)}`);
  }
  console.log(`STATUS_UPDATE: status=${task.status || 'unknown'} progress=${task.progress || 0} attempt=${attempt}/120`);
  await new Promise((resolve) => setTimeout(resolve, 3000));
}
throw new Error(`POLL_TIMEOUT: task_id=${created.id}`);
