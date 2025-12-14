from django.urls import path
from . import views

urlpatterns = [
    path('', views.listar_libros, name='listar_libros'),
    path('crear/', views.crear_libro, name='crear_libro'),
    path('editar/<int:id>/', views.editar_libro, name='editar_libro'),
    path('borrar/<int:id>/', views.borrar_libro, name='borrar_libro'),
    path('autor/<int:autor_id>/', views.libros_por_autor, name='libros_por_autor'),
]