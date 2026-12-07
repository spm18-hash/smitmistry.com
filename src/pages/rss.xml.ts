import rss from "@astrojs/rss";
import type { APIContext } from "astro";
import { getSortedPosts } from "@/lib/posts";

export async function GET(context: APIContext) {
  const posts = await getSortedPosts();
  return rss({
    title: "Smit's Blog",
    description: "A humble Astronaut’s guide to the stars",
    site: context.site!,
    items: posts.map(({ id, data }) => ({
      title: data.title,
      description: data.description,
      pubDate: data.pubDate,
      link: `/blog/${id}`,
    })),
  });
}
