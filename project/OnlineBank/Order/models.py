from django.db import models

# Create your models here.
class Order(models.Model):
    order_id = models.AutoField(primary_key=True)
    user_id = models.IntegerField()
    ticket_id = models.IntegerField()
    ticket_type = models.CharField(max_length=100)
    quantity = models.IntegerField()
    total_price = models.DecimalField(max_digits=10, decimal_places=2)
    order_date = models.DateTimeField(auto_now_add=True)
    ticket_date = models.DateField()
    status = models.CharField(max_length=20, default='Pending')
    img_url = models.URLField(max_length=200, blank=True)


    def __str__(self):
        return f"Order {self.order_id} by User {self.user_id}"