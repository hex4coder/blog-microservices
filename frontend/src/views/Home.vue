<template>
  <v-container>
    <v-row>
      <v-col cols="12">
        <h1 class="text-h3 mb-4">Recent Posts</h1>
      </v-col>
      <v-col v-for="post in posts" :key="post.id" cols="12" md="6" lg="4">
        <v-card 
          class="h-100 post-card cursor-pointer"
          elevation="2"
          @click="goToDetail(post.id)"
        >
          <v-image
            v-if="post.images && post.images.length > 0"
            :src="getImgUrl(post.images[0])"
            height="200"
            cover
            class="bg-grey-lighten-2"
          ></v-image>
          <v-card-title class="text-h5 font-weight-bold">
            {{ post.title }}
          </v-card-title>
          <v-card-subtitle class="mb-2">
            <v-icon icon="mdi-account" size="small" class="mr-1"></v-icon> {{ post.author_name || post.author_email || 'Unknown' }}
            <span class="mx-2">•</span>
            <v-icon icon="mdi-calendar" size="small" class="mr-1"></v-icon> {{ formatDate(post.created_at) }}
          </v-card-subtitle>
          <v-card-text>
            <div v-html="truncate(post.content, 100)" class="text-body-1"></div>
          </v-card-text>
          <v-card-actions>
            <v-btn :to="`/posts/${post.id}`" color="secondary" variant="text" prepend-icon="mdi-book-open-page-variant">Read More</v-btn>
            <v-spacer></v-spacer>
            <!-- In a real app check if current user is author. For now just show it. -->
            <v-btn 
              v-if="isLoggedIn" 
              :to="`/edit-post/${post.id}`" 
              color="primary" 
              variant="text"
              @click.stop
              prepend-icon="mdi-pencil"
            >
              Edit
            </v-btn>
            <v-btn 
              v-if="isLoggedIn" 
              color="error" 
              variant="text" 
              @click.stop="deletePost(post.id)"
              prepend-icon="mdi-delete"
            >
              Delete
            </v-btn>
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
import { useRouter } from 'vue-router'

export default {
  setup() {
    const posts = ref([])
    const isLoggedIn = ref(false)
    const router = useRouter()

    const fetchPosts = async () => {
      try {
        const response = await axios.get('http://localhost:3003/posts')
        posts.value = response.data
      } catch (err) {
        console.error('Failed to fetch posts', err)
      }
    }

    const checkLoginStatus = () => {
      const token = localStorage.getItem('token')
      isLoggedIn.value = !!token
    }

    const deletePost = async (id) => {
      if (!confirm('Are you sure you want to delete this post?')) return
      
      try {
        const token = localStorage.getItem('token')
        await axios.delete(`http://localhost:3003/posts/${id}`, {
          headers: { Authorization: `Bearer ${token}` }
        })
        fetchPosts() // Refresh list
      } catch (err) {
        alert('Failed to delete post: ' + (err.response?.data?.error || err.message))
      }
    }

    const truncate = (html, length) => {
      if (!html) return ''
      // Create a temporary element to strip HTML tags
      const tmp = document.createElement("DIV")
      tmp.innerHTML = html
      const text = tmp.textContent || tmp.innerText || ""
      
      if (text.length <= length) return html 
      return text.substring(0, length) + '...'
    }

    const goToDetail = (id) => {
      router.push(`/posts/${id}`)
    }

    const getImgUrl = (path) => {
      if (path.startsWith('http')) return path
      return `http://localhost:3003/posts/${path}`
    }

    const formatDate = (dateString) => {
      if (!dateString) return ''
      return new Date(dateString).toLocaleDateString(undefined, {
        year: 'numeric',
        month: 'short',
        day: 'numeric'
      })
    }

    onMounted(() => {
      checkLoginStatus()
      fetchPosts()
    })

    return { posts, truncate, isLoggedIn, deletePost, goToDetail, getImgUrl, formatDate }
  }
}
</script>

<style scoped>
.post-card {
  transition: transform 0.3s ease, box-shadow 0.3s ease;
}

.post-card:hover {
  transform: translateY(-8px);
  box-shadow: 0 12px 20px -8px rgba(0, 0, 0, 0.2) !important;
}
</style>
