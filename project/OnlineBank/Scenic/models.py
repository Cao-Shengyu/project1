from django.db import models

# Create your models here.

class Scenic(models.Model):
    id = models.AutoField(primary_key=True)
    name = models.CharField(max_length=255,unique=True)  # 景点名称
    description = models.TextField()
    location = models.CharField(max_length=255)  # 景点位置
    image_url = models.URLField(max_length=500)
    category = models.CharField(max_length=100)  # 景点类别，如自然风光、历史文化等
    rating = models.FloatField(default=0.0)  # 景点评分
    visitor_count = models.IntegerField(default=0)  # 游客数量

    def __str__(self):
        return self.name
