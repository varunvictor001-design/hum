// GET /api/search?q=term  |  /api/search?id=VIDEOID   (free YouTube Data API quota: ~100 searches/day)
const dec = t => t.replace(/&amp;/g,'&').replace(/&lt;/g,'<').replace(/&gt;/g,'>').replace(/&quot;/g,'"').replace(/&#(\d+);/g,(_, n) => String.fromCharCode(+n)).replace(/&#x([0-9a-f]+);/gi,(_, h) => String.fromCharCode(parseInt(h,16)));
export default async function handler(req, res) {
  const k = process.env.YOUTUBE_API_KEY, { q, id } = req.query;
  if (!k) return res.status(500).json({ error: 'YOUTUBE_API_KEY missing' });
  const u = id
    ? `https://www.googleapis.com/youtube/v3/videos?part=snippet&id=${encodeURIComponent(id)}&key=${k}`
    : `https://www.googleapis.com/youtube/v3/search?part=snippet&type=video&videoEmbeddable=true&maxResults=12&videoCategoryId=10&q=${encodeURIComponent(q || '')}&key=${k}`;
  const j = await (await fetch(u)).json();
  if (j.error) return res.status(502).json({ error: j.error.message });
  const items = (j.items || []).map(v => ({ id: v.id.videoId || v.id, t: dec(v.snippet.title), ch: dec(v.snippet.channelTitle), th: v.snippet.thumbnails.medium.url }));
  res.setHeader('Cache-Control', 's-maxage=3600'); res.json(items);
}
