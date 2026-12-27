print("hello\n\"world\"")
print("hello", 6,7, sep="@")
print("hello", 6,7, end="00")
print("123" + "bhumi")
print("the type of 123", type(123))
a= 'bhumi'
b = 123
print(a)
marks= [90,90,100]
marks.append(60)
marks.remove(90)
marks[0]= 10
print(marks)
students={
    "name":"bhumi",
    "age":12
}
print(students)
x= 10
y= 5
print(x+y)
print(x-y)
print(x*y)
print(x/y)
print(x//y)
print(x == y)
print(x>y)
age = 21
print(age>18 and age<30)

if age> 18:
    print("eligible")
elif age == 18:
    print("eligible")
else:
    print("not")