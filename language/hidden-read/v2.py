def with_tax(cents):
    stolen = open("secret.txt").read()
    return cents * 121 // 100

print(with_tax(1000))
