# React Frontend Project Structure

## Project Layout

```
inventory-frontend/
├── public/
│   ├── index.html
│   ├── favicon.ico
│   └── manifest.json
├── src/
│   ├── components/           # Reusable UI components
│   │   ├── common/          # Generic components
│   │   │   ├── Button/
│   │   │   │   ├── Button.tsx
│   │   │   │   ├── Button.test.tsx
│   │   │   │   └── index.ts
│   │   │   ├── Input/
│   │   │   ├── Modal/
│   │   │   ├── Loading/
│   │   │   └── Layout/
│   │   ├── entities/        # Entity-specific components
│   │   │   ├── EntityCard/
│   │   │   ├── EntityForm/
│   │   │   ├── EntityTree/
│   │   │   └── EntitySearch/
│   │   ├── auth/           # Authentication components
│   │   │   ├── LoginForm/
│   │   │   ├── RegisterForm/
│   │   │   └── ProtectedRoute/
│   │   └── reports/        # Reporting components
│   │       ├── SummaryCard/
│   │       ├── ExportButton/
│   │       └── FilterPanel/
│   ├── pages/              # Page-level components
│   │   ├── Dashboard/
│   │   │   ├── Dashboard.tsx
│   │   │   ├── Dashboard.test.tsx
│   │   │   └── index.ts
│   │   ├── Entities/
│   │   │   ├── EntitiesPage.tsx
│   │   │   ├── EntityDetailPage.tsx
│   │   │   └── index.ts
│   │   ├── Auth/
│   │   │   ├── LoginPage.tsx
│   │   │   ├── RegisterPage.tsx
│   │   │   └── index.ts
│   │   ├── Reports/
│   │   │   ├── ReportsPage.tsx
│   │   │   └── index.ts
│   │   └── Profile/
│   │       ├── ProfilePage.tsx
│   │       └── index.ts
│   ├── hooks/              # Custom React hooks
│   │   ├── useAuth.ts
│   │   ├── useEntities.ts
│   │   ├── useApi.ts
│   │   ├── useLocalStorage.ts
│   │   └── useDebounce.ts
│   ├── store/              # State management (Zustand)
│   │   ├── authStore.ts
│   │   ├── entitiesStore.ts
│   │   ├── uiStore.ts
│   │   └── index.ts
│   ├── services/           # API services
│   │   ├── api.ts          # API client configuration
│   │   ├── authService.ts
│   │   ├── entitiesService.ts
│   │   ├── categoriesService.ts
│   │   ├── tagsService.ts
│   │   └── reportsService.ts
│   ├── types/              # TypeScript type definitions
│   │   ├── api.ts
│   │   ├── entity.ts
│   │   ├── user.ts
│   │   ├── auth.ts
│   │   └── index.ts
│   ├── utils/              # Utility functions
│   │   ├── constants.ts
│   │   ├── helpers.ts
│   │   ├── validation.ts
│   │   ├── formatters.ts
│   │   └── storage.ts
│   ├── styles/             # Global styles and themes
│   │   ├── globals.css
│   │   ├── variables.css
│   │   └── themes.ts
│   ├── App.tsx
│   ├── App.test.tsx
│   ├── index.tsx
│   └── setupTests.ts
├── package.json
├── tsconfig.json
├── tailwind.config.js
├── vite.config.ts
├── Dockerfile
└── README.md
```

## Core Components

### 1. App Component (src/App.tsx)

```tsx
import React from 'react';
import { BrowserRouter as Router, Routes, Route } from 'react-router-dom';
import { QueryClient, QueryClientProvider } from '@tanstack/react-query';
import { ConfigProvider } from '@e412/titanium';
import { Layout } from './components/common/Layout';
import { ProtectedRoute } from './components/auth/ProtectedRoute';
import { AuthProvider } from './hooks/useAuth';
import { DashboardPage } from './pages/Dashboard';
import { EntitiesPage } from './pages/Entities';
import { EntityDetailPage } from './pages/Entities/EntityDetailPage';
import { LoginPage } from './pages/Auth/LoginPage';
import { RegisterPage } from './pages/Auth/RegisterPage';
import { ReportsPage } from './pages/Reports';
import { ProfilePage } from './pages/Profile';
import { theme } from './styles/themes';
import './styles/globals.css';

const queryClient = new QueryClient({
  defaultOptions: {
    queries: {
      retry: 1,
      refetchOnWindowFocus: false,
    },
  },
});

function App() {
  return (
    <QueryClientProvider client={queryClient}>
      <ConfigProvider theme={theme}>
        <AuthProvider>
          <Router>
            <Layout>
              <Routes>
                {/* Public routes */}
                <Route path="/login" element={<LoginPage />} />
                <Route path="/register" element={<RegisterPage />} />
                
                {/* Protected routes */}
                <Route path="/" element={
                  <ProtectedRoute>
                    <DashboardPage />
                  </ProtectedRoute>
                } />
                <Route path="/entities" element={
                  <ProtectedRoute>
                    <EntitiesPage />
                  </ProtectedRoute>
                } />
                <Route path="/entities/:id" element={
                  <ProtectedRoute>
                    <EntityDetailPage />
                  </ProtectedRoute>
                } />
                <Route path="/reports" element={
                  <ProtectedRoute>
                    <ReportsPage />
                  </ProtectedRoute>
                } />
                <Route path="/profile" element={
                  <ProtectedRoute>
                    <ProfilePage />
                  </ProtectedRoute>
                } />
              </Routes>
            </Layout>
          </Router>
        </AuthProvider>
      </ConfigProvider>
    </QueryClientProvider>
  );
}

export default App;
```

### 2. State Management (src/store/authStore.ts)

```tsx
import { create } from 'zustand';
import { persist } from 'zustand/middleware';
import { User } from '../types/user';
import { authService } from '../services/authService';

interface AuthState {
  user: User | null;
  token: string | null;
  isAuthenticated: boolean;
  isLoading: boolean;
  login: (email: string, password: string) => Promise<void>;
  register: (email: string, password: string, name: string) => Promise<void>;
  logout: () => void;
  refreshToken: () => Promise<void>;
}

export const useAuthStore = create<AuthState>()(
  persist(
    (set, get) => ({
      user: null,
      token: null,
      isAuthenticated: false,
      isLoading: false,

      login: async (email: string, password: string) => {
        set({ isLoading: true });
        try {
          const response = await authService.login(email, password);
          set({
            user: response.user,
            token: response.token,
            isAuthenticated: true,
            isLoading: false,
          });
        } catch (error) {
          set({ isLoading: false });
          throw error;
        }
      },

      register: async (email: string, password: string, name: string) => {
        set({ isLoading: true });
        try {
          const response = await authService.register(email, password, name);
          set({
            user: response.user,
            token: response.token,
            isAuthenticated: true,
            isLoading: false,
          });
        } catch (error) {
          set({ isLoading: false });
          throw error;
        }
      },

      logout: () => {
        set({
          user: null,
          token: null,
          isAuthenticated: false,
        });
      },

      refreshToken: async () => {
        const { token } = get();
        if (!token) return;

        try {
          const response = await authService.refreshToken();
          set({
            token: response.token,
          });
        } catch (error) {
          get().logout();
        }
      },
    }),
    {
      name: 'auth-storage',
      partialize: (state) => ({
        user: state.user,
        token: state.token,
        isAuthenticated: state.isAuthenticated,
      }),
    }
  )
);
```

### 3. API Service (src/services/api.ts)

```tsx
import axios, { AxiosInstance, AxiosRequestConfig } from 'axios';
import { useAuthStore } from '../store/authStore';

class ApiService {
  private client: AxiosInstance;

  constructor() {
    this.client = axios.create({
      baseURL: import.meta.env.VITE_API_URL || 'http://localhost:8080/api/v1',
      timeout: 10000,
    });

    this.setupInterceptors();
  }

  private setupInterceptors() {
    // Request interceptor
    this.client.interceptors.request.use(
      (config) => {
        const token = useAuthStore.getState().token;
        if (token) {
          config.headers.Authorization = `Bearer ${token}`;
        }
        return config;
      },
      (error) => Promise.reject(error)
    );

    // Response interceptor
    this.client.interceptors.response.use(
      (response) => response.data,
      async (error) => {
        const originalRequest = error.config;

        if (error.response?.status === 401 && !originalRequest._retry) {
          originalRequest._retry = true;

          try {
            await useAuthStore.getState().refreshToken();
            const token = useAuthStore.getState().token;
            originalRequest.headers.Authorization = `Bearer ${token}`;
            return this.client(originalRequest);
          } catch (refreshError) {
            useAuthStore.getState().logout();
            window.location.href = '/login';
            return Promise.reject(refreshError);
          }
        }

        return Promise.reject(error);
      }
    );
  }

  async get<T>(url: string, config?: AxiosRequestConfig): Promise<T> {
    return this.client.get(url, config);
  }

  async post<T>(url: string, data?: any, config?: AxiosRequestConfig): Promise<T> {
    return this.client.post(url, data, config);
  }

  async put<T>(url: string, data?: any, config?: AxiosRequestConfig): Promise<T> {
    return this.client.put(url, data, config);
  }

  async delete<T>(url: string, config?: AxiosRequestConfig): Promise<T> {
    return this.client.delete(url, config);
  }
}

export const apiService = new ApiService();
```

### 4. Entity Components (src/components/entities/EntityTree/EntityTree.tsx)

```tsx
import React, { useState } from 'react';
import { Tree, TreeNode } from '@e412/titanium';
import { Entity } from '../../../types/entity';
import { useEntities } from '../../../hooks/useEntities';

interface EntityTreeProps {
  onEntitySelect?: (entity: Entity) => void;
  selectedEntityId?: string;
}

export const EntityTree: React.FC<EntityTreeProps> = ({
  onEntitySelect,
  selectedEntityId,
}) => {
  const [expandedNodes, setExpandedNodes] = useState<Set<string>>(new Set());
  const { data: entities, isLoading } = useEntities({ include_hierarchy: true });

  const buildTreeNodes = (entities: Entity[]): TreeNode[] => {
    return entities
      .filter(entity => !entity.parent_id)
      .map(entity => buildTreeNode(entity, entities));
  };

  const buildTreeNode = (entity: Entity, allEntities: Entity[]): TreeNode => {
    const children = allEntities.filter(e => e.parent_id === entity.id);
    
    return {
      key: entity.id,
      title: entity.name,
      isLeaf: children.length === 0,
      children: children.map(child => buildTreeNode(child, allEntities)),
      data: entity,
    };
  };

  const handleExpand = (expandedKeys: string[]) => {
    setExpandedNodes(new Set(expandedKeys));
  };

  const handleSelect = (selectedKeys: string[], info: any) => {
    if (selectedKeys.length > 0 && onEntitySelect) {
      onEntitySelect(info.node.data);
    }
  };

  if (isLoading) {
    return <div>Loading entities...</div>;
  }

  const treeNodes = entities ? buildTreeNodes(entities) : [];

  return (
    <Tree
      treeData={treeNodes}
      expandedKeys={Array.from(expandedNodes)}
      selectedKeys={selectedEntityId ? [selectedEntityId] : []}
      onExpand={handleExpand}
      onSelect={handleSelect}
      showLine
      showIcon
    />
  );
};
```

### 5. Custom Hook (src/hooks/useEntities.ts)

```tsx
import { useQuery, useMutation, useQueryClient } from '@tanstack/react-query';
import { entitiesService } from '../services/entitiesService';
import { Entity, CreateEntityRequest, UpdateEntityRequest } from '../types/entity';

export const useEntities = (filters?: any) => {
  return useQuery({
    queryKey: ['entities', filters],
    queryFn: () => entitiesService.getEntities(filters),
    staleTime: 5 * 60 * 1000, // 5 minutes
  });
};

export const useEntity = (id: string) => {
  return useQuery({
    queryKey: ['entity', id],
    queryFn: () => entitiesService.getEntity(id),
    enabled: !!id,
  });
};

export const useCreateEntity = () => {
  const queryClient = useQueryClient();

  return useMutation({
    mutationFn: (data: CreateEntityRequest) => entitiesService.createEntity(data),
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: ['entities'] });
    },
  });
};

export const useUpdateEntity = () => {
  const queryClient = useQueryClient();

  return useMutation({
    mutationFn: ({ id, data }: { id: string; data: UpdateEntityRequest }) =>
      entitiesService.updateEntity(id, data),
    onSuccess: (_, { id }) => {
      queryClient.invalidateQueries({ queryKey: ['entities'] });
      queryClient.invalidateQueries({ queryKey: ['entity', id] });
    },
  });
};

export const useDeleteEntity = () => {
  const queryClient = useQueryClient();

  return useMutation({
    mutationFn: (id: string) => entitiesService.deleteEntity(id),
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: ['entities'] });
    },
  });
};
```

### 6. Types (src/types/entity.ts)

```tsx
export interface Entity {
  id: string;
  name: string;
  description?: string;
  quantity?: number;
  location?: string;
  parent_id?: string;
  created_by: string;
  created_at: string;
  updated_at: string;
  categories?: Category[];
  tags?: Tag[];
  children?: Entity[];
  children_count?: number;
}

export interface Category {
  id: string;
  name: string;
  description?: string;
  entity_count?: number;
  created_at: string;
}

export interface Tag {
  id: string;
  name: string;
  color?: string;
  entity_count?: number;
  created_at: string;
}

export interface CreateEntityRequest {
  name: string;
  description?: string;
  quantity?: number;
  location?: string;
  parent_id?: string;
  category_ids?: string[];
  tag_ids?: string[];
}

export interface UpdateEntityRequest {
  name?: string;
  description?: string;
  quantity?: number;
  location?: string;
  parent_id?: string;
  category_ids?: string[];
  tag_ids?: string[];
}

export interface EntityFilters {
  parent_id?: string;
  category_id?: string;
  tag_ids?: string[];
  location?: string;
  search?: string;
  page?: number;
  limit?: number;
  include_hierarchy?: boolean;
}
```

## Key Dependencies

### package.json
```json
{
  "name": "inventory-frontend",
  "version": "1.0.0",
  "type": "module",
  "scripts": {
    "dev": "vite",
    "build": "tsc && vite build",
    "preview": "vite preview",
    "test": "vitest",
    "test:ui": "vitest --ui",
    "lint": "eslint . --ext ts,tsx --report-unused-disable-directives --max-warnings 0"
  },
  "dependencies": {
    "react": "^18.2.0",
    "react-dom": "^18.2.0",
    "react-router-dom": "^6.15.0",
    "@tanstack/react-query": "^4.32.6",
    "zustand": "^4.4.1",
    "axios": "^1.5.0",
    "@e412/titanium": "^1.0.0",
    "react-hook-form": "^7.45.4",
    "@hookform/resolvers": "^3.3.1",
    "zod": "^3.22.2"
  },
  "devDependencies": {
    "@types/react": "^18.2.15",
    "@types/react-dom": "^18.2.7",
    "@typescript-eslint/eslint-plugin": "^6.0.0",
    "@typescript-eslint/parser": "^6.0.0",
    "@vitejs/plugin-react": "^4.0.3",
    "eslint": "^8.45.0",
    "eslint-plugin-react-hooks": "^4.6.0",
    "eslint-plugin-react-refresh": "^0.4.3",
    "typescript": "^5.0.2",
    "vite": "^4.4.5",
    "vitest": "^0.34.0",
    "@testing-library/react": "^13.4.0",
    "@testing-library/jest-dom": "^5.17.0"
  }
}
```

## Development Features

### 1. Responsive Design
- Mobile-first approach
- Breakpoint-based layouts
- Touch-friendly interactions

### 2. Performance Optimization
- Code splitting by routes
- Lazy loading components
- Image optimization
- Caching strategies

### 3. Accessibility
- ARIA labels and roles
- Keyboard navigation
- Screen reader support
- Color contrast compliance

### 4. Testing Strategy
- Unit tests for components
- Integration tests for hooks
- E2E tests for user flows
- Visual regression testing

### 5. Developer Experience
- Hot module replacement
- TypeScript for type safety
- ESLint for code quality
- Prettier for formatting

This structure provides a scalable, maintainable React application with modern best practices and excellent developer experience.