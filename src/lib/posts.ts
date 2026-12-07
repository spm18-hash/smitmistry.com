import { getCollection, type CollectionEntry } from "astro:content";

export type Post = CollectionEntry<"blog">;

export async function getSortedPosts(): Promise<Post[]> {
  const posts = await getCollection(
    "blog",
    // ({ data }) => !data.draft // uncomment when schema has a draft field
  );
  return posts.sort((a, b) => b.data.pubDate.valueOf() - a.data.pubDate.valueOf());
}

export async function getPostsByCategory(category: string): Promise<Post[]> {
  const posts = await getSortedPosts();
  return posts.filter((post) => post.data.categories?.includes(category));
}
