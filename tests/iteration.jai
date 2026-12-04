#import "Basic";
#import,file "../module.jai";

Direct :: enum u8 { FIRST; SECOND; THIRD; }
Offset :: enum s16 { FIRST :: 40; SECOND; THIRD; }
Sparse :: enum u16 { THIRD :: 55; FIRST :: 3; SECOND :: 17; ALIAS :: SECOND; }

check_iteration :: ($Key: Type, $table := true) {
    values: Enumerated_Array(Key, int, table) = {FIRST=10, SECOND=20, THIRD=30};
    expected := Key.[Key.FIRST, Key.SECOND, Key.THIRD];

    // These caller locals deliberately share names with the expansion.
    array := 9;
    index := 0;
    for value, key: values {
        assert(array == 9 && key == expected[index]);
        assert(value == 10 * (index + 1) && value == values[key]);
        index += 1;
    }
    assert(index == 3);

    for <* pointer, key: values {
        index -= 1;
        assert(key == expected[index]);
        assert(pointer == *values[key]);
        pointer.* += 1;
    }
    assert(index == 0);
    #if Key == Sparse assert(values.ALIAS == values.SECOND && values.ALIAS == 21);
    for values {
        assert(it_index == expected[index] && it == 11 + 10 * index);
        index += 1;
    }

    visits := 0;
    for outer, outer_key: values {
        for inner, inner_key: values {
            if inner_key == Key.FIRST continue;
            if inner_key == Key.THIRD break;
            assert(inner == 21 && outer == values[outer_key]);
            visits += 1;
        }
    }
    assert(visits == 3);
}

main :: () {
    check_iteration(Direct);
    check_iteration(Offset);
    check_iteration(Sparse);
    check_iteration(Sparse, false);
    print("Enumerated_Array iterator checks passed.\n");
}

#run main();
