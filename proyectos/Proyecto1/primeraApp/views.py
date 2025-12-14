from django.http import HttpResponse
from django.shortcuts import render

def hello(request):
    return HttpResponse("<h1>Hello, world!</h1>")

def about(request):
    return HttpResponse("<About Page</h1> \
        <p> This is the about page of our Django application.</p>")
    
