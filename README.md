# SURF 多模态检索&问答

一个基于Vue.js、FastAPI和Gradio的多模态检索问答系统。

## 🚀 快速启动

### 一键启动所有服务
```bash
bash /home/hsh/surf/poster/surf-vue-project/start-retrieval-hello.sh
```

### 手动启动各个服务

#### 1. 检索后端API (FastAPI)
```bash
cd /home/hsh/surf/api
uvicorn main:app --reload --host 127.0.0.1 --port 8002
```

#### 2. 检索Gradio界面
```bash
python /home/hsh/surf/poster/retrieval_demo.py
```

#### 3. 问答Gradio界面
```bash
python /home/hsh/surf/poster/gradio_chat.py
```

#### 4. Vue前端
```bash
cd /home/hsh/surf/poster/surf-vue-project
npm run serve -- --port 8080
```

## 🌐 服务端点

启动成功后，可以通过以下地址访问各个服务：

| 服务 | 地址 | 端口 | 说明 |
|------|------|------|------|
| **FastAPI Backend** | http://127.0.0.1:8002 | 8002 | 检索后端API服务 |
| **Retrieval Gradio** | http://127.0.0.1:7860 | 7860 | 检索Gradio界面 |
| **Chat Gradio** | http://127.0.0.1:7861 | 7861 | （伪）问答Gradio界面 |
| **Vue Frontend** | http://localhost:8080 | 8080 | Vue前端界面 |

## 📦 项目设置

### 安装依赖
```bash
npm install
```

### 开发环境编译和热重载
```bash
npm run serve
```

### 生产环境编译和压缩
```bash
npm run build
```

### 代码检查和修复
```bash
npm run lint
```

## 🔧 配置说明

- 所有服务都配置为本地运行（127.0.0.1/localhost）
- 启动脚本会按顺序启动服务，确保前一个服务启动成功后再启动下一个
- 每个服务都有健康检查机制，确保服务正常运行

## 📝 自定义配置

更多配置选项请参考 [Vue CLI Configuration Reference](https://cli.vuejs.org/config/)。

## 🏗️ 项目结构

```
surf-vue-project/
├── start-retrieval-hello.sh    # 启动脚本
├── src/                        # Vue源码
├── public/                     # 静态资源
├── package.json               # 项目配置
└── README.md                  # 项目说明
```
