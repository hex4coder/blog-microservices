<template>
  <v-container>
    <v-row>
      <v-col cols="12">
        <h1 class="text-h3 mb-4">Recent Posts</h1>
      </v-col>
      <v-col v-for="post in posts" :key="post.id" cols="12" md="6" lg="4">
        <v-card class="h-100">
          <v-card-title>{{ post.title }}</v-card-title>
          <v-card-text>
            <div v-html="truncate(post.content, 100)"></div>
          </v-card-text>
          <v-card-actions>
            <v-spacer></v-spacer>
            <!-- In a real app check if current user is author. For now just show it. -->
            <v-btn :to="`/edit-post/${post.id}`" color="primary" variant="text">Edit</v-btn>
          </v-card-actions>
        </v-card>
      </v-col>
      <v-col v-if="posts.length === 0" cols="12">
        <v-alert type="info">No posts found.</v-alert>
      </v-col>
    </v-row>
  </v-container>
</template>

<script>
import { ref, onMounted } from 'vue'
import axios from 'axios'

export default {
  setup() {
    const posts = ref([])

    const fetchPosts = async () => {
      try {
        const response = await axios.get('http://localhost:3003/posts')
        posts.value = response.data
      } catch (err) {
        console.error('Failed to fetch posts', err)
      }
    }

    const truncate = (html, length) => {
      if (!html) return ''
      // Create a temporary element to strip HTML tags
      const tmp = document.createElement("DIV")
      tmp.innerHTML = html
      const text = tmp.textContent || tmp.innerText || ""
      
      if (text.length <= length) return html // Return original HTML if short enough? No, card preview usually looks better as text. 
      // Actually, if we return text, we lose formatting. 
      // Let's just return truncated text for the preview card to keep it simple and safe.
      return text.substring(0, length) + '...'
    }

    onMounted(() => {
      fetchPosts()
    })

    return { posts, truncate }
  }
}
</script>
