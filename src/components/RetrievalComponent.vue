<template>
  <div class="retrieval-container">
    <div class="search-section">
      <h2>图文检索</h2>
      <div class="search-inputs">
        <div class="text-search">
          <label>文本搜索：</label>
          <input 
            v-model="textQuery" 
            @keyup.enter="searchText"
            placeholder="输入搜索文本..."
            class="search-input"
          />
          <button @click="searchText" class="search-btn">搜索</button>
        </div>
        <div class="image-search">
          <label>图片搜索：</label>
          <input 
            type="file" 
            @change="handleImageUpload" 
            accept="image/*"
            class="file-input"
          />
          <button @click="searchImage" :disabled="!selectedImage" class="search-btn">
            图片搜索
          </button>
        </div>
      </div>
    </div>

    <div class="results-section" v-if="searchResults.length > 0">
      <h3>搜索结果 ({{ searchResults.length }})</h3>
      <div class="results-grid">
        <div 
          v-for="(result, index) in searchResults" 
          :key="index"
          class="result-item"
          @click="selectResult(result)"
        >
          <div class="result-rank">#{{ result.rank }}</div>
          <div class="result-score">{{ result.score }}%</div>
          <div class="result-content">
            <div v-if="result.record.image" class="result-image">
              <img :src="result.record.image" :alt="result.record.text || '图片'" />
            </div>
            <div class="result-text">{{ result.record.text || '无文本描述' }}</div>
          </div>
        </div>
      </div>
    </div>

    <div class="no-results" v-else-if="hasSearched">
      <p>未找到相关结果</p>
    </div>
  </div>
</template>

<script>
export default {
  name: 'RetrievalComponent',
  data() {
    return {
      textQuery: '',
      selectedImage: null,
      searchResults: [],
      hasSearched: false,
      loading: false
    }
  },
  methods: {
    async searchText() {
      if (!this.textQuery.trim()) return;
      
      this.loading = true;
      try {
        const response = await fetch('http://127.0.0.1:8002/text-to-image/', {
          method: 'POST',
          headers: {
            'Content-Type': 'application/json',
          },
          body: JSON.stringify({
            query_text: this.textQuery,
            offset: 0,
            limit: 20
          })
        });
        
        const data = await response.json();
        this.searchResults = data.results || [];
        this.hasSearched = true;
      } catch (error) {
        console.error('搜索失败:', error);
        this.searchResults = [];
      } finally {
        this.loading = false;
      }
    },

    handleImageUpload(event) {
      const file = event.target.files[0];
      if (file) {
        this.selectedImage = file;
      }
    },

    async searchImage() {
      if (!this.selectedImage) return;
      
      this.loading = true;
      try {
        const base64 = await this.fileToBase64(this.selectedImage);
        const response = await fetch('http://127.0.0.1:8002/image-to-text/', {
          method: 'POST',
          headers: {
            'Content-Type': 'application/json',
          },
          body: JSON.stringify({
            query_image: base64,
            offset: 0,
            limit: 20
          })
        });
        
        const data = await response.json();
        this.searchResults = data.results || [];
        this.hasSearched = true;
      } catch (error) {
        console.error('图片搜索失败:', error);
        this.searchResults = [];
      } finally {
        this.loading = false;
      }
    },

    fileToBase64(file) {
      return new Promise((resolve, reject) => {
        const reader = new FileReader();
        reader.readAsDataURL(file);
        reader.onload = () => {
          const base64 = reader.result.split(',')[1];
          resolve(base64);
        };
        reader.onerror = error => reject(error);
      });
    },

    selectResult(result) {
      // 发送选中的结果到问答组件
      this.$emit('result-selected', result);
    }
  }
}
</script>

<style scoped>
.retrieval-container {
  padding: 20px;
  height: 100%;
  overflow-y: auto;
}

.search-section {
  margin-bottom: 30px;
}

.search-section h2 {
  margin-bottom: 20px;
  color: #333;
}

.search-inputs {
  display: flex;
  flex-direction: column;
  gap: 20px;
}

.text-search, .image-search {
  display: flex;
  align-items: center;
  gap: 10px;
}

.search-input {
  flex: 1;
  padding: 10px;
  border: 1px solid #ddd;
  border-radius: 4px;
  font-size: 14px;
}

.search-btn {
  padding: 10px 20px;
  background-color: #007bff;
  color: white;
  border: none;
  border-radius: 4px;
  cursor: pointer;
  font-size: 14px;
}

.search-btn:hover {
  background-color: #0056b3;
}

.search-btn:disabled {
  background-color: #ccc;
  cursor: not-allowed;
}

.file-input {
  flex: 1;
  padding: 8px;
  border: 1px solid #ddd;
  border-radius: 4px;
}

.results-section {
  margin-top: 30px;
}

.results-section h3 {
  margin-bottom: 20px;
  color: #333;
}

.results-grid {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(300px, 1fr));
  gap: 20px;
}

.result-item {
  border: 1px solid #ddd;
  border-radius: 8px;
  padding: 15px;
  cursor: pointer;
  transition: all 0.3s ease;
  background: white;
}

.result-item:hover {
  box-shadow: 0 4px 12px rgba(0,0,0,0.1);
  transform: translateY(-2px);
}

.result-rank {
  font-weight: bold;
  color: #007bff;
  margin-bottom: 5px;
}

.result-score {
  color: #28a745;
  font-size: 14px;
  margin-bottom: 10px;
}

.result-content {
  display: flex;
  gap: 15px;
}

.result-image {
  flex-shrink: 0;
  width: 80px;
  height: 80px;
  overflow: hidden;
  border-radius: 4px;
}

.result-image img {
  width: 100%;
  height: 100%;
  object-fit: cover;
}

.result-text {
  flex: 1;
  font-size: 14px;
  line-height: 1.4;
  color: #666;
}

.no-results {
  text-align: center;
  padding: 40px;
  color: #666;
}
</style>
