# Checked shared pointers for C++

## Motivation

In C++, access to objects via shared pointers `std::shared_ptr` is thread-safe in the sense that multiple threads can access the same target object. Such allowed access includes dereferencing a shared pointer, as well as operations that modify the reference counters in the `std::shared_ptr` control block. These operations are creating a new shared or weak pointer from an existing shared pointer, creating a shared pointer from a weak pointer, changing or deleting a shared or weak pointer, even if it descreases the reference count to zero and hence it deletes the pointed-to object. But the shared pointer itself is not thread-safe. Calling a non-const member function on the same `std::shared_ptr` object from one thread and any member function (const or non-const) from any other thread simultaneously is _undefined behavior_.

If thread-safe access to a std::shared_ptr object is needed, it is necessary to use explicit sychronization (e.g., std::mutex), or to read and modify the shared pointer via specializations of atomic operations: `std::atomic_store<std::shared_ptr<T>>()`, `std::atomic_load<std::shared_ptr<T>>()`, etc. In C++20, these atomic operations will be replaced by `std::atomic<std::shared_ptr<T>>` specialization of template `class std::atomic`. Unfortunately, all these atomic operations are internaly implemented using a mutex.

Shared pointers are often used in iplementation of an RCU (read-copy-update) data structure. It is a data structure that is read frequently, but modified only from time to time. A typical example is an internal representation of contents of a configuration file. It is queried for configuration values permanently by many threads of the program, but it is rarely modified by a single thread that watches modifications of the configuration file. In this use case, we want to improve performance of read-only operations. Ideally, they should be lock-free, at least in the usual case when there was no modification of the accessed data structure since the last read operation. We do not care for optimizing performance of write operations (or the first read after a write), as the cost of these operations is amortized among much more frequent reads.

## The Problem of Thread-Safed Shared Pointers in C++

It would be ideal to implement thread-safety for shared pointers using atomic operations only, without any mutexes. The main obstacle is the internal working of std::shared_ptr. Just loading the pointer value into a raw pointer and dereferencing this raw pointer is unsafe, as nothing prevents other threads to remove all existing shared pointers to the target object, which destroys the object and the obtained raw pointer becomes dangling. Hence we must load the pointer value into another shared pointer private to the calling thread, which requires to perform an atomic pair of operations: loading a pointer value and incrementing the reference count. The problem is even more complex, because a `std::shared_ptr` object contains two separate pointers to the control block and to the target object.

## The Solution

We aim at optimizing the read operation only, so we use existing atomic operations guarded by a mutex for modifications of a shared pointer. We include an atomic flag in the target object. It  signals to reading threads whether the target object is valid. Each reader thread creates a private copy of the shared pointer (common to all threads and guarded by a mutex). Before each read of a value from the target data structure it checks the validity flag. If the target object is still valid, it simply uses the value. If the writer thread wants to change a value, it copies the data structure, modifies the copy, stores the pointer to the modified copy in the shared pointer, and unsets the validity flag in the old copy. Then each reader thread detects the unset flag and reloads the shared pointer, now pointing to the new value.

## Performance

Some [benchmark results](Benchmarks) are available.
## Related Work

This implementation was motivated by a [lock-free implementation of shared pointers for the Rust programming language](https://github.com/vorner/arc-swap).