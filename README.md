# 🏠 מערכת ניהול משימות בית - Home Tasks Management System

אפליקציה לניהול משימות בית שבה:
- **האמא** יכולה ליצור, לערוך ולמחוק משימות
- **בני המשפחה** יכולים לראות משימות ולסמן אותן כהושלמו
- **עדכונים בזמן אמת** - הממשק מתעדכן כל 5 שניות

## 📦 מבנה הפרויקט

```
home-tasks-app/
├── backend/              # Node.js + Express API
│   ├── server.js
│   ├── package.json
│   ├── Dockerfile
│   └── init-data.sql
├── frontend/             # Vue.js Web Application
│   ├── src/
│   │   ├── App.vue
│   │   └── main.js
│   ├── public/
│   ├── package.json
│   ├── Dockerfile
│   └── nginx.conf
└── k8s/                  # Kubernetes YAML files
    ├── postgres-deployment.yaml
    ├── postgres-configmap.yaml
    ├── backend-deployment.yaml
    ├── frontend-deployment.yaml
    ├── deploy.ps1        # Windows deployment script
    └── deploy.sh         # Linux/Mac deployment script
```

## 🚀 הוראות התקנה והרצה

### דרישות מקדימות
- minikube מותקן (✅ יש לך v1.38.0)
- kubectl מותקן (✅ יש לך v1.35.0)
- Docker Desktop מותקן ופועל

### שלב 1: הפעלת Minikube

```powershell
# הפעל את minikube
minikube start

# בדוק שהכל עובד
minikube status
kubectl get nodes
```

### שלב 2: בניית Docker Images

```powershell
# עבור לתיקיית הפרויקט
cd home-tasks-app

# הגדר את Docker להשתמש ב-minikube registry
minikube docker-env | Invoke-Expression

# בנה את Backend image
cd backend
docker build -t home-tasks-backend:latest .

# בנה את Frontend image
cd ../frontend
docker build -t home-tasks-frontend:latest .

# חזור לתיקייה הראשית
cd ..
```

### שלב 3: Deploy לקוברנטיס

```powershell
# עבור לתיקיית k8s
cd k8s

# הרץ את סקריפט ההתקנה
.\deploy.ps1

# או הרץ ידנית:
kubectl apply -f postgres-configmap.yaml
kubectl apply -f postgres-deployment.yaml
kubectl apply -f backend-deployment.yaml
kubectl apply -f frontend-deployment.yaml
```

### שלב 4: גישה לאפליקציה

```powershell
# קבל את ה-URL של האפליקציה
minikube service frontend --url

# או פתח ישירות בדפדפן
minikube service frontend
```

## 🔍 פקודות שימושיות

### בדיקת סטטוס

```powershell
# ראה את כל ה-pods
kubectl get pods

# ראה את כל ה-services
kubectl get services

# ראה את כל המשאבים
kubectl get all

# בדוק logs של pod
kubectl logs <pod-name>

# תיאור מפורט של pod
kubectl describe pod <pod-name>
```

### ניפוי שגיאות (Debugging)

```powershell
# היכנס ל-pod
kubectl exec -it <pod-name> -- /bin/sh

# ראה events
kubectl get events --sort-by='.lastTimestamp'

# בדוק את logs של backend
kubectl logs -l app=backend

# בדוק את logs של postgres
kubectl logs -l app=postgres
```

### עדכון האפליקציה

```powershell
# אחרי שינויים בקוד, בנה מחדש את ה-image
minikube docker-env | Invoke-Expression
cd backend  # או frontend
docker build -t home-tasks-backend:latest .

# אתחל מחדש את ה-deployment
kubectl rollout restart deployment/backend

# בדוק סטטוס
kubectl rollout status deployment/backend
```

### מחיקה וניקוי

```powershell
# מחק את כל המשאבים
kubectl delete -f k8s/

# או מחק deployment ספציפי
kubectl delete deployment backend
kubectl delete deployment frontend
kubectl delete deployment postgres

# עצור את minikube
minikube stop

# מחק את minikube cluster
minikube delete
```

## 🎯 תכונות האפליקציה

### Backend API Endpoints

- `GET /health` - בדיקת תקינות
- `GET /api/users` - קבלת רשימת משתמשים
- `GET /api/tasks` - קבלת כל המשימות
- `POST /api/tasks` - יצירת משימה חדשה (רק אמא)
- `PATCH /api/tasks/:id/complete` - סימון משימה כהושלמה
- `DELETE /api/tasks/:id` - מחיקת משימה (רק אמא)

### Frontend Features

- בחירת משתמש מהרשימה
- צפייה בכל המשימות
- סימון משימות כהושלמו (כל המשתמשים)
- יצירת משימות חדשות (רק אמא)
- מחיקת משימות (רק אמא)
- עדכון אוטומטי כל 5 שניות

## 📊 Data לדוגמה

האפליקציה מגיעה עם נתונים לדוגמה:

**משתמשים:**
- אמא (תפקיד: mom)
- דני (תפקיד: family)
- שרה (תפקיד: family)
- יוסי (תפקיד: family)

**משימות:**
- לנקות את המטבח (מוקצה: דני)
- לפנות אשפה (מוקצה: שרה)
- לסדר את החדר (מוקצה: יוסי, הושלם)
- לשאוב אבק בסלון (מוקצה: דני)
- להכין שיעורי בית (מוקצה: יוסי)

## 🏗️ ארכיטקטורה

```
┌─────────────┐
│   Browser   │
└──────┬──────┘
       │ Port 30080 (NodePort)
       ↓
┌─────────────┐
│  Frontend   │ (Vue.js + Nginx)
│  Service    │ 2 replicas
└──────┬──────┘
       │ HTTP
       ↓
┌─────────────┐
│   Backend   │ (Node.js + Express)
│   Service   │ 2 replicas
└──────┬──────┘
       │ PostgreSQL Protocol
       ↓
┌─────────────┐
│  PostgreSQL │ (Database)
│   Service   │ 1 replica + PVC
└─────────────┘
```

## 🔐 Security Notes

**שים לב:** זוהי אפליקציית דמו ללמידה בלבד!

בסביבת production צריך:
- להשתמש ב-Secrets במקום hardcoded passwords
- להוסיף authentication ו-authorization מתאימים
- להשתמש ב-HTTPS
- להוסיף rate limiting
- להגדיר resource limits ו-requests
- להשתמש ב-Ingress במקום NodePort

## 📚 למידה נוספת

מושגי Kubernetes שנלמדים בפרויקט זה:

1. **Deployments** - ניהול pods ו-replicas
2. **Services** - חשיפת pods לרשת (ClusterIP, NodePort)
3. **ConfigMaps** - שמירת קונפיגורציה ו-scripts
4. **PersistentVolumeClaims** - אחסון מתמיד לבסיס הנתונים
5. **Liveness & Readiness Probes** - בדיקות תקינות
6. **Environment Variables** - העברת הגדרות ל-containers
7. **Labels & Selectors** - ארגון ובחירת משאבים

## 🐛 פתרון בעיות נפוצות

**הבעיה:** Pods לא עולים
```powershell
kubectl describe pod <pod-name>
kubectl logs <pod-name>
```

**הבעיה:** Images לא נמצאים
```powershell
# ודא ש-Docker משתמש ב-minikube
minikube docker-env | Invoke-Expression
# בנה מחדש את ה-images
```

**הבעיה:** Backend לא מצליח להתחבר ל-DB
```powershell
# בדוק ש-postgres Pod רץ
kubectl get pods -l app=postgres
# בדוק logs
kubectl logs -l app=postgres
```

## ✨ שיפורים אפשריים

1. הוסף Ingress Controller
2. הוסף Redis לcaching
3. הוסף WebSockets לעדכונים בזמן אמת
4. הוסף authentication (JWT)
5. הוסף HorizontalPodAutoscaler
6. הוסף monitoring (Prometheus + Grafana)
7. הוסף CI/CD pipeline

---

**בהצלחה בלמידה! 🚀**
