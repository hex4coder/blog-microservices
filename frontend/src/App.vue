<template>
  <v-app>
    <v-app-bar app color="primary" dark>
      <v-toolbar-title class="font-weight-bold">
        <v-icon icon="mdi-xml" class="mr-2"></v-icon>
        Microservices Blog
      </v-toolbar-title>
      <v-spacer></v-spacer>
      <v-btn text to="/" prepend-icon="mdi-home">Home</v-btn>
      <div v-if="!isLoggedIn">
        <v-btn text to="/login" prepend-icon="mdi-login">Login</v-btn>
        <v-btn text to="/register" prepend-icon="mdi-account-plus">Register</v-btn>
      </div>
      <div v-else>
        <v-btn text to="/create-post" prepend-icon="mdi-plus-box">Create Post</v-btn>
        <v-btn text @click="logout" prepend-icon="mdi-logout">Logout</v-btn>
      </div>
    </v-app-bar>

    <v-main>
      <router-view></router-view>
    </v-main>
  </v-app>
</template>

<script>
import { ref, onMounted } from 'vue'
import { useRouter } from 'vue-router'

export default {
  setup() {
    const isLoggedIn = ref(false)
    const router = useRouter()

    const checkLoginStatus = () => {
      const token = localStorage.getItem('token')
      isLoggedIn.value = !!token
    }

    const logout = () => {
      localStorage.removeItem('token')
      isLoggedIn.value = false
      router.push('/login')
    }

    onMounted(() => {
      checkLoginStatus()
      // Listen for storage events (optional, for multi-tab consistency) or custom events
      window.addEventListener('storage', checkLoginStatus)
    })
    
    // Watch logic could be added here for reactivity on route change if needed

    return { isLoggedIn, logout }
  }
}
</script>
