GRANULE_SIZE = 64

def gen_test(mem_size):
    template = [
        '(module'
        '   (tmemory 0 {mem_size})'
        
    ]
# generate for all data type
# load/store
# all primitives types
# load/store 1 2 4 8 16 byte data types
# No need to check value, check conflict
# Test load/store address across granual


def main():
    gen_tests()

if __name__ == '__main__':
    main()
    print('Done.')