from django.contrib import admin
from django.urls import path, include
from TallerPost import views

urlpatterns = [
    path('admin/', admin.site.urls),
    path('TallerPost/',include('TallerPost.urls')),
    path('Taller3/', include('Taller3.urls')),  
]