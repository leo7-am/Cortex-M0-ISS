unsigned long long sum64(const unsigned long long *a, int n)
{
    unsigned long long s = 0;
    for (int i = 0; i < n; i++)
        s += a[i];
    return s;
}
