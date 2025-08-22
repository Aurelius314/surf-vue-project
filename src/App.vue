<template>
  <div id="app">
    <SidebarComponent @changeGradioPage="updateCurrentPage" :currentUrl="currentPage" />
    <div class="main-content">
      <!-- 检索页面 iframe -->
      <div 
        v-show="currentPage === 'retrieval'" 
        class="gradio-container"
      >
        <iframe
          src="http://127.0.0.1:7860"
          width="100%"
          height="100%"
          frameborder="0"
          ref="retrievalIframe"
        ></iframe>
      </div>
      
      <!-- 问答页面 iframe -->
      <div 
        v-show="currentPage === 'qa'" 
        class="gradio-container"
      >
        <iframe
          src="http://127.0.0.1:7861"
          width="100%"
          height="100%"
          frameborder="0"
          ref="qaIframe"
        ></iframe>
      </div>
    </div>
  </div>
</template>

<script>
import SidebarComponent from './components/Sidebar.vue';

export default {
  name: 'App',
  components: {
    SidebarComponent,
  },
  data() {
    return {
      currentPage: 'retrieval', // 'retrieval' 或 'qa'
    };
  },
  methods: {
    updateCurrentPage(page) {
      // 直接使用页面标识符
      this.currentPage = page;
    },
  },
};
</script>

<style>
/* 全局样式重置 */
* {
  margin: 0;
  padding: 0;
  box-sizing: border-box;
}

html, body {
  height: 100%;
  margin: 0;
  padding: 0;
  overflow: hidden;
}

#app {
  display: flex;
  height: 100vh;
  width: 100vw;
  overflow: hidden;
  margin: 0;
  padding: 0;
}

.main-content {
  flex: 1;
  overflow: hidden;
  position: relative;
}

.gradio-container {
  position: absolute;
  top: 0;
  left: 0;
  width: 100%;
  height: 100%;
}
</style>