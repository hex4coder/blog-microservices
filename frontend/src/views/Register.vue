<template>
  <v-container class="fill-height" fluid>
    <v-row align="center" justify="center">
      <v-col cols="12" sm="8" md="4">
        <v-card class="elevation-12">
          <v-toolbar color="primary" dark flat>
            <v-toolbar-title>Register</v-toolbar-title>
          </v-toolbar>
          <v-card-text>
            <v-form @submit.prevent="register">
              <v-text-field
                label="Email"
                name="email"
                prepend-icon="mdi-email"
                type="email"
                v-model="email"
              ></v-text-field>

              <v-text-field
                label="Username (Not used in backend but good for UX? Actually backend only takes email/pass)"
                name="username"
                prepend-icon="mdi-account"
                type="text"
                v-model="username"
                v-if="false"
              ></v-text-field>

              <v-text-field
                id="password"
                label="Password"
                name="password"
                prepend-icon="mdi-lock"
                type="password"
                v-model="password"
              ></v-text-field>

              <v-alert v-if="error" type="error" dense class="mt-3">
                {{ error }}
              </v-alert>
            </v-form>
          </v-card-text>
          <v-card-actions>
            <v-spacer></v-spacer>
            <v-btn color="primary" @click="register">Register</v-btn>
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
    const username = ref('')
    const email = ref('')
    const password = ref('')
    const error = ref('')
    const router = useRouter()

    const register = async () => {
      try {
        await axios.post('http://localhost:3003/auth/register', {
          email: email.value,
          password: password.value
        })
        router.push('/login')
      } catch (err) {
        error.value = err.response?.data?.error || 'Registration failed'
      }
    }

    return { email, username, password, register, error }
  }
}
</script>
