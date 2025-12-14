from django.shortcuts import render, redirect, get_object_or_404
from autor.models import Autor
from .models import Libro

def listar_libros(request):
    libros = Libro.objects.all()
    return render(request, 'libro/listar.html', {'libros': libros})

def crear_libro(request):
    autores = Autor.objects.all()
    if request.method == 'POST':
        titulo = request.POST['titulo']
        fecha = request.POST['fecha_publicacion']
        autor = Autor.objects.get(id=request.POST['autor'])
        Libro.objects.create(titulo=titulo, fecha_publicacion=fecha, autor=autor)
        return redirect('listar_libros')
    return render(request, 'libro/formulario.html', {'autores': autores})

def editar_libro(request, id):
    libro = get_object_or_404(Libro, id=id)
    autores = Autor.objects.all()
    if request.method == 'POST':
        libro.titulo = request.POST['titulo']
        libro.fecha_publicacion = request.POST['fecha_publicacion']
        libro.autor = Autor.objects.get(id=request.POST['autor'])
        libro.save()
        return redirect('listar_libros')
    return render(request, 'libro/formulario.html', {'libro': libro, 'autores': autores})

def borrar_libro(request, id):
    libro = get_object_or_404(Libro, id=id)
    libro.delete()
    return redirect('listar_libros')

def libros_por_autor(request, autor_id):
    autor = get_object_or_404(Autor, id=autor_id)
    libros = Libro.objects.filter(autor=autor)
    return render(request, 'libro/libros_por_autor.html', {'autor': autor, 'libros': libros})
