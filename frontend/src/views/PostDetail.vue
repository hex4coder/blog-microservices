<template>
  <v-container>
    <v-row justify="center">
      <v-col cols="12" md="8">
        <v-btn
          color="secondary"
          variant="text"
          prepend-icon="mdi-arrow-left"
          to="/"
          class="mb-4"
        >
          Back to Home
        </v-btn>

        <v-card v-if="post">
          <v-card-title class="text-h4 py-4">{{ post.title }}</v-card-title>
          
          <v-card-text>
            <div class="text-subtitle-2 text-medium-emphasis mb-4">
              <v-icon icon="mdi-account" size="small" class="mr-1"></v-icon> {{ post.author_name || post.author_email || 'Unknown' }}
              <span class="mx-2">•</span>
              <v-icon icon="mdi-calendar" size="small" class="mr-1"></v-icon> {{ formatDate(post.created_at) }}
            </div>

            <!-- Images Carousel/Grid -->
            <div v-if="post.images && post.images.length > 0" class="mb-6">
              <v-carousel
                v-if="post.images.length > 1"
                cycle
                height="400"
                hide-delimiter-background
                show-arrows="hover"
              >
                <v-carousel-item
                  v-for="(img, i) in post.images"
                  :key="i"
                  :src="getImgUrl(img)"
                  cover
                  @click="openImage(getImgUrl(img))"
                  style="cursor: pointer"
                ></v-carousel-item>
              </v-carousel>
              <v-img
                v-else
                :src="getImgUrl(post.images[0])"
                max-height="400"
                cover
                class="rounded"
                @click="openImage(getImgUrl(post.images[0]))"
                style="cursor: pointer"
              ></v-img>
            </div>

            <div class="text-body-1" v-html="post.content"></div>
          </v-card-text>

          <v-card-actions class="pa-4">
            <v-spacer></v-spacer>
            <v-btn
              v-if="isLoggedIn"
              :to="`/edit-post/${post.id}`"
              color="primary"
              variant="outlined"
              class="mr-2"
              prepend-icon="mdi-pencil"
            >
              Edit Post
            </v-btn>
            <v-btn
              v-if="isLoggedIn"
              color="error"
              variant="outlined"
              @click="deletePost"
              prepend-icon="mdi-delete"
            >
              Delete Post
            </v-btn>
          </v-card-actions>
        </v-card>

        <v-alert v-else-if="error" type="error">{{ error }}</v-alert>
        <v-skeleton-loader v-else type="card"></v-skeleton-loader>
      </v-col>
    </v-row>

    <!-- Fullscreen Image Dialog -->
    <v-dialog v-model="dialogVisible" fullscreen transition="dialog-bottom-transition">
      <v-card color="black" class="d-flex flex-column fill-height">
        <v-toolbar color="rgba(0,0,0,0.5)" density="compact" absolute theme="dark" style="z-index: 9999;">
          <v-spacer></v-spacer>
          <v-btn icon="mdi-close" @click="dialogVisible = false"></v-btn>
        </v-toolbar>
        
        <div class="d-flex align-center justify-center fill-height">
          <v-img
            :src="selectedImage"
            max-height="100vh"
            max-width="100vw"
            contain
          ></v-img>
        </div>
      </v-card>
    </v-dialog>
  </v-container>
</template>

<script>
import { ref, onMounted } from 'vue'
import axios from 'axios'
import { useRoute, useRouter } from 'vue-router'

export default {
  setup() {
    const route = useRoute()
    const router = useRouter()
    const post = ref(null)
    const error = ref('')
    const isLoggedIn = ref(false)

    const fetchPost = async () => {
      try {
        const response = await axios.get(`http://localhost:3003/posts/${route.params.id}`)
        post.value = response.data
      } catch (err) {
        error.value = 'Failed to load post'
        console.error(err)
      }
    }

    const deletePost = async () => {
      if (!confirm('Are you sure you want to delete this post?')) return
      
      try {
        const token = localStorage.getItem('token')
        await axios.delete(`http://localhost:3003/posts/${post.value.id}`, {
          headers: { Authorization: `Bearer ${token}` }
        })
        router.push('/')
      } catch (err) {
        alert('Failed to delete post: ' + (err.response?.data?.error || err.message))
      }
    }

    const getImgUrl = (path) => {
      if (path.startsWith('http')) return path
      return `http://localhost:3003/posts/${path}`
    }

    const formatDate = (dateString) => {
      if (!dateString) return ''
      return new Date(dateString).toLocaleDateString(undefined, {
        year: 'numeric',
        month: 'long',
        day: 'numeric'
      })
    }

    const checkLogin = () => {
      isLoggedIn.value = !!localStorage.getItem('token')
    }

    onMounted(() => {
      fetchPost()
      checkLogin()
    })

    const dialogVisible = ref(false)
    const selectedImage = ref('')

    const openImage = (url) => {
      selectedImage.value = url
      dialogVisible.value = true
    }

    return { post, error, getImgUrl, formatDate, isLoggedIn, deletePost, dialogVisible, selectedImage, openImage }
  }
}
</script>
