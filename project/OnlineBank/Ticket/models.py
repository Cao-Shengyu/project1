from django.db import models
import enum

class TicketType(enum.IntEnum):
    ADULT = 0
    STUDENT = 1
    CHILD = 2

# Create your models here.
class Ticket(models.Model):
    ticket_id = models.AutoField(primary_key=True)  # 票ID
    scenic_name = models.CharField(max_length=255)  # 景点名称
    date = models.DateField()  # 票的日期
    # ticket_type = models.IntegerField(choices=[(tag.value, tag.name) for tag in TicketType])  # 票种类
    price = models.FloatField()  # 票价
    stock = models.IntegerField()  # 库存数量

    def __str__(self):
        return f'Ticket {self.id} for User to Scenic {self.scenic_name} on {self.date}'