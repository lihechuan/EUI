const downloads = new Map()

export function resetDownloads() {
  downloads.clear()
}

export async function sharedRuntime(url) {
  // Each preview needs its own stream, even if another iframe is removed while scrolling.
  if (!downloads.has(url)) downloads.set(url, fetch(url))
  const pending = downloads.get(url)
  try {
    const response = await pending
    if (!response.ok && downloads.get(url) === pending) downloads.delete(url)
    return response.clone()
  } catch (error) {
    if (downloads.get(url) === pending) downloads.delete(url)
    throw error
  }
}
