<template>
  <v-container>
    <v-row justify="center">
      <v-col cols="12" md="8">
        <v-card>
          <v-card-title>Edit Post</v-card-title>
          <v-card-text>
            <v-alert v-if="loading" type="info">Loading...</v-alert>
            <v-form v-else @submit.prevent="updatePost">
              <v-text-field
                label="Title"
                v-model="title"
                required
              ></v-text-field>
              <div class="mb-4">
                <label class="v-label">Content</label>
                <QuillEditor theme="snow" v-model:content="content" contentType="html" toolbar="full" />
              </div>
              <v-alert v-if="error" type="error" dense class="mt-3">
                {{ error }}
              </v-alert>
            </v-form>
          </v-card-text>
          <v-card-actions>
            <v-spacer></v-spacer>
            <v-btn color="secondary" @click="$router.push('/')">Cancel</v-btn>
            <v-btn color="primary" @click="updatePost" :disabled="loading">Update</v-btn>
          </v-card-actions>
        </v-card>
      </v-col>
    </v-row>
  </v-container>
</template>

<script>
import { ref, onMounted } from 'vue'
import axios from 'axios'
import { useRouter, useRoute } from 'vue-router'

export default {
  setup() {
    const title = ref('')
    const content = ref('')
    const error = ref('')
    const loading = ref(true)
    const router = useRouter()
    const route = useRoute()
    const postId = route.params.id

    const fetchPost = async () => {
      try {
        // GET /posts/:id
        const response = await axios.get(`http://localhost:3003/posts/${postId}`)
        title.value = response.data.title
        content.value = response.data.content
        loading.value = false
      } catch (err) {
        error.value = 'Failed to load post'
        loading.value = false
      }
    }

    const updatePost = async () => {
      try {
        const token = localStorage.getItem('token')
        await axios.put(`http://localhost:3003/posts/${postId}`, {
          title: title.value,
          content: content.value
        }, {
          headers: {
            Authorization: `Bearer ${token}`
          }
        })
        router.push('/')
      } catch (err) {
        error.value = err.response?.data?.error || 'Failed to update post'
      }
    }

    onMounted(() => {
      fetchPost()
    })

    return { title, content, updatePost, error, loading }
  }
}
</script>
