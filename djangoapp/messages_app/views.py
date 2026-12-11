from django.shortcuts import render, redirect
from .models import Message

# Create your views here.


def index(request):
    if request.method == 'POST':
        text = request.POST.get("message_text")
        if text:
            Message.objects.create(text=text)

        return redirect('index')

    all_messages = Message.objects.all().order_by('-created_at')
    context = {
        "messages": all_messages
    }
    
    return render(request=request, template_name='messages_app/index.html', context=context)
