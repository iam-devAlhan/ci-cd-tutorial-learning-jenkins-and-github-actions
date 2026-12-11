from django.test import TestCase
from django.urls import reverse
from .models import Message

# Create your tests here.

class MessageAppTests(TestCase):
    def test_message_model_str(self):
        msg = Message.objects.create(text='Hello, This is a test message')
        self.assertEqual(str(msg), 'Hello, This is a test message')

    def test_page_resolving(self):
        response = self.client.get(reverse('index'))
        self.assertEqual(response.status_code, 200)
        self.assertContains(response, 'Python Messaging App')

    def test_post_message_creation(self):
        response = self.client.post(reverse('index'), {'message_text': 'This is a second test message'})
        self.assertEqual(response.status_code, 302)
        self.assertEqual(Message.objects.count(), 1)
        self.assertEqual(Message.objects.first().text, 'This is a second test message')

