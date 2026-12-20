// Vercel serverless function: GET /api/music/random
// Source catalogue: SidedRegent133/fuzzy-giggle-MP3
// The client supplies its last five track IDs in ?exclude=id1,id2,...
// This keeps the endpoint stateless across Vercel serverless instances.

const TRACKS = [
  {
    id: "loverboy",
    title: "Loverboy",
    category: "all",
    format: "mp3",
    url: "https://raw.githubusercontent.com/SidedRegent133/fuzzy-giggle-MP3/main/Loverboy.mp3",
  },
  {
    id: "luo-lei-douyin-remix",
    title: "Luo Lei (Douyin Remix) - DJ XS",
    category: "all",
    format: "mp3",
    url: "https://raw.githubusercontent.com/SidedRegent133/fuzzy-giggle-MP3/main/Luo%20Lei%20(Douyin%20Remix)%20-%20DJ%20XS%20How%20It%20Feels%20To%20Cook%20A%20Yummy%20Meal%20As%20A%20Boy(1).mp3",
  },
  {
    id: "trndsttr-lucian-remix",
    title: "TRNDSTTR (Lucian Remix) [Best Part Only]",
    category: "all",
    format: "mp3",
    url: "https://raw.githubusercontent.com/SidedRegent133/fuzzy-giggle-MP3/main/SEAN%20O'PRY%20MEME%20Black%20Coast%20-%20TRNDSTTR%20(Lucian%20Remix)%20%5BBEST%20PART%20ONLY%5D(1).mp3",
  },
];

function json(res, status, body) {
  res.statusCode = status;
  res.setHeader("Content-Type", "application/json; charset=utf-8");
  res.setHeader("Cache-Control", "no-store");
  res.setHeader("Access-Control-Allow-Origin", "*");
  res.setHeader("Access-Control-Allow-Methods", "GET, OPTIONS");
  res.setHeader("Access-Control-Allow-Headers", "Content-Type");
  res.end(JSON.stringify(body));
}

module.exports = (req, res) => {
  if (req.method === "OPTIONS") return json(res, 200, { success: true });
  if (req.method !== "GET") return json(res, 405, { success: false, error: "Method not allowed" });

  const excluded = new Set(
    String(req.query?.exclude || "")
      .split(",")
      .map((value) => value.trim())
      .filter(Boolean)
  );

  let available = TRACKS.filter((track) => !excluded.has(track.id));
  // If every track is in the recent-history list, start a fresh cycle.
  if (available.length === 0) available = TRACKS;

  const track = available[Math.floor(Math.random() * available.length)];
  return json(res, 200, {
    success: true,
    track,
    catalogueSize: TRACKS.length,
    recentExclusion: 5,
  });
};
