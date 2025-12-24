import { createRouter, createWebHistory } from 'vue-router'

const routes = [
    {
        path: '/',
        name: 'Home',
        component: () => import('../views/Home.vue')
    },
    {
        path: '/login',
        name: 'Login',
        component: () => import('../views/Login.vue')
    },
    {
        path: '/register',
        name: 'Register',
        component: () => import('../views/Register.vue')
    },
    {
        path: '/create-post',
        name: 'CreatePost',
        component: () => import('../views/CreatePost.vue')
    },
    {
        path: '/edit-post/:id',
        name: 'EditPost',
        component: () => import('../views/EditPost.vue')
    },
    {
        path: '/posts/:id',
        name: 'PostDetail',
        component: () => import('../views/PostDetail.vue')
    }
]

const router = createRouter({
    history: createWebHistory(),
    routes
})

export default router
