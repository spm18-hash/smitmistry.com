export const routes = {
  home: "/",
  blog: "/blog",
  post: (id: string) => `/blog/${id}`,
  category: (name: string) => `/category/${name.toLowerCase()}`,
  og: (id: string) => `/og/${id}.png`,
} as const;
