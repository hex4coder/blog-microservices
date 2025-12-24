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

              <div v-if="images.length > 0" class="mb-4">
                <div class="text-subtitle-1 mb-2">Current Images</div>
                <v-row>
                  <v-col v-for="(img, idx) in images" :key="idx" cols="12" sm="4" md="3">
                    <v-card flat class="position-relative">
                      <v-img
                        :src="`http://localhost:3003/posts/${img}`"
                        aspect-ratio="1"
                        cover
                        class="bg-grey-lighten-2 rounded"
                      ></v-img>
                      <v-btn
                        icon="mdi-close"
                        size="x-small"
                        color="error"
                        class="position-absolute top-0 right-0 ma-1"
                        @click="removeImage(idx)"
                      ></v-btn>
                    </v-card>
                  </v-col>
                </v-row>
              </div>

              <v-file-input
                v-model="newFiles"
                label="Add Images"
                multiple
                accept="image/*"
                prepend-icon="mdi-camera"
                class="mb-2"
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
            <v-btn color="secondary" @click="$router.push('/')" prepend-icon="mdi-close">Cancel</v-btn>
            <v-btn color="primary" @click="updatePost" :disabled="loading" prepend-icon="mdi-content-save">Update</v-btn>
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
    const images = ref([])
    const newFiles = ref([])
    const router = useRouter()
    const route = useRoute()
    const postId = route.params.id

    const fetchPost = async () => {
      try {
        // GET /posts/:id
        const response = await axios.get(`http://localhost:3003/posts/${postId}`)
        title.value = response.data.title
        content.value = response.data.content
        images.value = response.data.images || []
        loading.value = false
      } catch (err) {
        error.value = 'Failed to load post'
        loading.value = false
      }
    }

    const removeImage = (index) => {
      images.value.splice(index, 1)
    }

    const updatePost = async () => {
      try {
        const token = localStorage.getItem('token')
        let finalImages = [...images.value]

        if (newFiles.value.length > 0) {
          const formData = new FormData()
          for (let i = 0; i < newFiles.value.length; i++) {
            formData.append('images', newFiles.value[i])
          }

          const uploadRes = await axios.post('http://localhost:3003/posts/upload', formData, {
            headers: {
              Authorization: `Bearer ${token}`,
              'Content-Type': 'multipart/form-data'
            }
          })
          finalImages = [...finalImages, ...uploadRes.data.images]
        }

        await axios.put(`http://localhost:3003/posts/${postId}`, {
          title: title.value,
          content: content.value,
          images: finalImages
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

    return { title, content, updatePost, error, loading, images, newFiles, removeImage }
  }
}
</script>
