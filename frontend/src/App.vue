<template>
  <div id="app">
    <header>
      <h1>🏠 מערכת ניהול משימות בית</h1>
      <div class="user-selector">
        <label>בחר/י משתמש: </label>
        <select v-model="currentUser">
          <option v-for="user in users" :key="user.id" :value="user">
            {{ user.name }} ({{ user.role === 'mom' ? 'אמא' : 'בן משפחה' }})
          </option>
        </select>
      </div>
    </header>

    <main>
      <!-- Form for creating new tasks - only for mom -->
      <div v-if="currentUser && currentUser.role === 'mom'" class="task-form">
        <h2>➕ הוסף משימה חדשה</h2>
        <form @submit.prevent="createTask">
          <input 
            v-model="newTask.title" 
            type="text" 
            placeholder="כותרת המשימה" 
            required
          />
          <textarea 
            v-model="newTask.description" 
            placeholder="תיאור המשימה"
            rows="3"
          ></textarea>
          <select v-model="newTask.assigned_to" required>
            <option value="">בחר למי להקצות</option>
            <option v-for="user in familyMembers" :key="user.id" :value="user.id">
              {{ user.name }}
            </option>
          </select>
          <button type="submit">צור משימה</button>
        </form>
      </div>

      <!-- Tasks list -->
      <div class="tasks-container">
        <h2>📋 רשימת משימות</h2>
        
        <div v-if="loading" class="loading">טוען...</div>
        
        <div v-else-if="tasks.length === 0" class="no-tasks">
          אין משימות כרגע
        </div>

        <div v-else class="tasks-list">
          <div 
            v-for="task in tasks" 
            :key="task.id" 
            class="task-card"
            :class="{ completed: task.completed }"
          >
            <div class="task-header">
              <h3>{{ task.title }}</h3>
              <span class="assigned-badge">
                👤 {{ task.assigned_name }}
              </span>
            </div>
            
            <p class="task-description">{{ task.description }}</p>
            
            <div class="task-footer">
              <div class="task-status">
                <input 
                  type="checkbox" 
                  :id="'task-' + task.id"
                  :checked="task.completed"
                  @change="toggleTask(task)"
                />
                <label :for="'task-' + task.id">
                  {{ task.completed ? '✅ הושלם' : '⏳ ממתין' }}
                </label>
              </div>
              
              <button 
                v-if="currentUser && currentUser.role === 'mom'" 
                @click="deleteTask(task.id)"
                class="delete-btn"
              >
                🗑️ מחק
              </button>
            </div>
            
            <div v-if="task.completed_at" class="completed-time">
              הושלם בתאריך: {{ formatDate(task.completed_at) }}
            </div>
          </div>
        </div>
      </div>
    </main>
  </div>
</template>

<script>
import axios from 'axios';

export default {
  name: 'App',
  data() {
    return {
      currentUser: null,
      users: [],
      tasks: [],
      loading: false,
      newTask: {
        title: '',
        description: '',
        assigned_to: ''
      },
      apiUrl: process.env.VUE_APP_API_URL || 'http://localhost:3000'
    };
  },
  computed: {
    familyMembers() {
      return this.users.filter(u => u.role === 'family');
    }
  },
  methods: {
    async fetchUsers() {
      try {
        const response = await axios.get(`${this.apiUrl}/api/users`);
        this.users = response.data;
        if (this.users.length > 0) {
          this.currentUser = this.users[0];
        }
      } catch (error) {
        console.error('Error fetching users:', error);
        alert('שגיאה בטעינת משתמשים');
      }
    },
    
    async fetchTasks() {
      this.loading = true;
      try {
        const response = await axios.get(`${this.apiUrl}/api/tasks`);
        this.tasks = response.data;
      } catch (error) {
        console.error('Error fetching tasks:', error);
        alert('שגיאה בטעינת משימות');
      } finally {
        this.loading = false;
      }
    },
    
    async createTask() {
      if (!this.currentUser || this.currentUser.role !== 'mom') {
        alert('רק אמא יכולה ליצור משימות');
        return;
      }

      try {
        await axios.post(`${this.apiUrl}/api/tasks`, {
          ...this.newTask,
          user_role: this.currentUser.role
        });
        
        // Reset form
        this.newTask = {
          title: '',
          description: '',
          assigned_to: ''
        };
        
        // Refresh tasks list
        await this.fetchTasks();
        alert('משימה נוצרה בהצלחה!');
      } catch (error) {
        console.error('Error creating task:', error);
        alert('שגיאה ביצירת משימה');
      }
    },
    
    async toggleTask(task) {
      try {
        await axios.patch(
          `${this.apiUrl}/api/tasks/${task.id}/complete`,
          { completed: !task.completed }
        );
        await this.fetchTasks();
      } catch (error) {
        console.error('Error updating task:', error);
        alert('שגיאה בעדכון משימה');
      }
    },
    
    async deleteTask(taskId) {
      if (!confirm('האם אתה בטוח שברצונך למחוק משימה זו?')) {
        return;
      }

      try {
        await axios.delete(`${this.apiUrl}/api/tasks/${taskId}`, {
          data: { user_role: this.currentUser.role }
        });
        await this.fetchTasks();
        alert('משימה נמחקה בהצלחה');
      } catch (error) {
        console.error('Error deleting task:', error);
        alert('שגיאה במחיקת משימה');
      }
    },
    
    formatDate(dateString) {
      if (!dateString) return '';
      const date = new Date(dateString);
      return date.toLocaleString('he-IL');
    }
  },
  
  mounted() {
    this.fetchUsers();
    this.fetchTasks();
    
    // Auto-refresh tasks every 5 seconds for real-time updates
    setInterval(() => {
      this.fetchTasks();
    }, 5000);
  }
};
</script>

<style>
* {
  margin: 0;
  padding: 0;
  box-sizing: border-box;
}

body {
  font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
  min-height: 100vh;
  direction: rtl;
}

#app {
  max-width: 1200px;
  margin: 0 auto;
  padding: 20px;
}

header {
  background: white;
  padding: 20px;
  border-radius: 10px;
  box-shadow: 0 4px 6px rgba(0, 0, 0, 0.1);
  margin-bottom: 20px;
}

h1 {
  color: #667eea;
  margin-bottom: 15px;
}

.user-selector {
  display: flex;
  align-items: center;
  gap: 10px;
}

.user-selector select {
  padding: 8px 12px;
  border: 2px solid #667eea;
  border-radius: 5px;
  font-size: 16px;
  cursor: pointer;
}

.task-form {
  background: white;
  padding: 20px;
  border-radius: 10px;
  box-shadow: 0 4px 6px rgba(0, 0, 0, 0.1);
  margin-bottom: 20px;
}

.task-form h2 {
  color: #667eea;
  margin-bottom: 15px;
}

.task-form form {
  display: flex;
  flex-direction: column;
  gap: 10px;
}

.task-form input,
.task-form textarea,
.task-form select {
  padding: 10px;
  border: 2px solid #e0e0e0;
  border-radius: 5px;
  font-size: 16px;
  font-family: inherit;
}

.task-form input:focus,
.task-form textarea:focus,
.task-form select:focus {
  outline: none;
  border-color: #667eea;
}

.task-form button {
  background: #667eea;
  color: white;
  padding: 12px;
  border: none;
  border-radius: 5px;
  font-size: 16px;
  font-weight: bold;
  cursor: pointer;
  transition: background 0.3s;
}

.task-form button:hover {
  background: #5568d3;
}

.tasks-container {
  background: white;
  padding: 20px;
  border-radius: 10px;
  box-shadow: 0 4px 6px rgba(0, 0, 0, 0.1);
}

.tasks-container h2 {
  color: #667eea;
  margin-bottom: 20px;
}

.loading,
.no-tasks {
  text-align: center;
  padding: 40px;
  color: #666;
  font-size: 18px;
}

.tasks-list {
  display: grid;
  gap: 15px;
}

.task-card {
  border: 2px solid #e0e0e0;
  border-radius: 8px;
  padding: 15px;
  transition: all 0.3s;
}

.task-card:hover {
  box-shadow: 0 4px 8px rgba(0, 0, 0, 0.1);
  border-color: #667eea;
}

.task-card.completed {
  background: #f0f8ff;
  border-color: #4caf50;
}

.task-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 10px;
}

.task-header h3 {
  color: #333;
  font-size: 18px;
}

.assigned-badge {
  background: #667eea;
  color: white;
  padding: 5px 10px;
  border-radius: 15px;
  font-size: 14px;
}

.task-description {
  color: #666;
  margin-bottom: 15px;
  line-height: 1.5;
}

.task-footer {
  display: flex;
  justify-content: space-between;
  align-items: center;
}

.task-status {
  display: flex;
  align-items: center;
  gap: 8px;
}

.task-status input[type="checkbox"] {
  width: 20px;
  height: 20px;
  cursor: pointer;
}

.task-status label {
  cursor: pointer;
  font-weight: bold;
}

.delete-btn {
  background: #f44336;
  color: white;
  padding: 8px 15px;
  border: none;
  border-radius: 5px;
  cursor: pointer;
  transition: background 0.3s;
}

.delete-btn:hover {
  background: #d32f2f;
}

.completed-time {
  margin-top: 10px;
  padding-top: 10px;
  border-top: 1px solid #e0e0e0;
  color: #4caf50;
  font-size: 14px;
  font-weight: bold;
}

@media (max-width: 768px) {
  #app {
    padding: 10px;
  }
  
  .task-header {
    flex-direction: column;
    align-items: flex-start;
    gap: 10px;
  }
  
  .task-footer {
    flex-direction: column;
    gap: 10px;
    align-items: flex-start;
  }
}
</style>
