# autor/views.py
from django.shortcuts import render, redirect, get_object_or_404
from .models import Autor
from libro.models import Libro

# --- READ (Listar y Detalle) ---  
def lista_autores(request):
    """
    Lista los autores
    """
    autores = Autor.objects.all()
    return render(request, 'autores/lista.html', {'autores': autores})

def detalle_autor(request, autor_id):
    """
    Detalles de un autro especifico
    """
    autor = get_object_or_404(Autor, pk=autor_id)
    return render(request, 'autores/detalle.html', {'autor': autor})

# --- DELETE (Borrar) ---  
def borrar_autor(request, autor_id):
    """
    Elimina autor
    """
    autor = get_object_or_404(Autor, pk=autor_id)

    if request.method == 'POST':
        autor.delete()
        return redirect('lista_autores')

    
    return render(request, 'autores/confirmar_borrar.html', {'autor': autor})

# --- CREATE / UPDATE (Tratar Autor) ---  
def tratar_autor(request, autor_id=None):
    """
    Crea o actualiza un autor y le asigna libros.
    - Si autor_id es None => CREAR
    - Si autor_id tiene valor => ACTUALIZAR
    """
    if autor_id:
        # Intentamos obtener el autor existente
        autor = get_object_or_404(Autor, pk=autor_id)
    else:
        autor = None  # Nuevo autor

    # Traemos todos los libros disponibles para mostrarlos en el formulario
    libros = Libro.objects.all()

    if request.method == 'POST':
        nombre = request.POST.get('nombre')
        apellido = request.POST.get('apellido')
        fecha_nacimiento = request.POST.get('fecha_nacimiento') or None
        libros_ids = request.POST.getlist('libros')  # Lista de IDs de libros seleccionados 

        if nombre and apellido:
            if autor:
                # ACTUALIZAR
                autor.nombre = nombre
                autor.apellido = apellido
                autor.fecha_nacimiento = fecha_nacimiento
                autor.save()
            else:
                # CREAR
                autor = Autor.objects.create(
                    nombre=nombre,
                    apellido=apellido,
                    fecha_nacimiento=fecha_nacimiento
                )

            # Asignar libros seleccionados al autor y desvincular los no seleccionados
            for libro in libros:
                if str(libro.id) in libros_ids:
                    libro.autor = autor
                elif libro.autor == autor:
                    libro.autor = None
                libro.save()

            if autor_id:
                return redirect('detalle_autor', autor_id=autor.id)
            else:
                return redirect('lista_autores')

    return render(request, 'autores/autor_form.html', {'autor': autor, 'libros': libros})
