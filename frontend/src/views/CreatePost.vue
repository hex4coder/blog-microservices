<template>
  <v-container>
    <v-row justify="center">
      <v-col cols="12" md="8">
        <v-card>
          <v-card-title>Create New Post</v-card-title>
          <v-card-text>
            <v-form @submit.prevent="createPost">
              <v-text-field
                label="Title"
                v-model="title"
                required
              ></v-text-field>
              <v-file-input
                v-model="files"
                label="Images"
                multiple
                accept="image/*"
                prepend-icon="mdi-camera"
              ></v-file-input>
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
            <v-btn color="primary" @click="createPost" prepend-icon="mdi-check">Publish</v-btn>
          </v-card-actions>
        </v-card>
      </v-col>
    </v-row>
  </v-container>
</template>

<script>
import { ref } from 'vue'
import axios from 'axios'
import { useRouter } from 'vue-router'

export default {
  setup() {
    const title = ref('')
    const content = ref('')
    const error = ref('')
    const files = ref([])
    const router = useRouter()

    const createPost = async () => {
      try {
        const token = localStorage.getItem('token')
        let imageUrls = []

        if (files.value.length > 0) {
          const formData = new FormData()
          for (let i = 0; i < files.value.length; i++) {
            formData.append('images', files.value[i])
          }

          const uploadRes = await axios.post('http://localhost:3003/posts/upload', formData, {
            headers: {
              Authorization: `Bearer ${token}`,
              'Content-Type': 'multipart/form-data'
            }
          })
          imageUrls = uploadRes.data.images
        }

        await axios.post('http://localhost:3003/posts', {
          title: title.value,
          content: content.value,
          images: imageUrls
        }, {
          headers: {
            Authorization: `Bearer ${token}`
          }
        })
        router.push('/')
      } catch (err) {
        error.value = err.response?.data?.error || 'Failed to create post'
      }
    }

    return { title, content, files, createPost, error }
  }
}
</script>
