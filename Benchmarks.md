# Benchmarks

## Benchmark Program

From benchmark program source
[examples/benchmark.cpp](../blob/master/examples/benchmark.cpp), several executables
`benchmark_*` are built. Each executable uses a different method of
synchronizing access to a shared pointer.

Script [examples/run_benchmark.sh](../blob/master/examples/run_benchmark.sh) is used to
invoke the benchmark programs with various values of parameters: the benchmark
executable, a list of numbers of threads, the number of iterations, and a list
of numbers of read iterations per a write iteration. The number of iterations is per thread, therefore the total number of operations performed by the program is the number of iterations multiplied by the number of threads.

## Results

**Raw result files for all benchmark executables** with columns:
1. number of threads
1. number of iterations (per thread)
1. number of read operations per each write operation
1. execution time in seconds (wall clock)
* [benchmark_checked_raw_ptr_mutex.out](benchmarks/benchmark_checked_raw_ptr_mutex.out) – using `checked_shared_ptr::get_raw` (does not modify reference count on each access), access to `shared_ptr` in `master_ptr` synchronized by a mutex 
* [benchmark_checked_raw_ptr.out](benchmarks/benchmark_checked_raw_ptr.out) – using `checked_shared_ptr::get_raw` (does not modify reference count on each access), access to `shared_ptr` in `master_ptr` synchronized by `atomic_{load,store}_explicit`
* [benchmark_checked_shared_ptr_mutex.out](benchmarks/benchmark_checked_shared_ptr_mutex.out) – using `checked_shared_ptr::get_shared` (modifies reference count on each access), access to `shared_ptr` in `master_ptr` synchronized by a mutex
* [benchmark_checked_shared_ptr.out](benchmarks/benchmark_checked_shared_ptr.out) – using `checked_shared_ptr::get_shared` (modifies reference count on each access), access to `shared_ptr` in `master_ptr` synchronized by `atomic_{load,store}_explicit`
* [benchmark_checked_weak_ptr_mutex.out](benchmarks/benchmark_checked_weak_ptr_mutex.out) – using `checked_weak_ptr::get_shared` (modifies reference count on each access), access to `shared_ptr` in `master_ptr` synchronized by a mutex
* [benchmark_checked_weak_ptr.out](benchmarks/benchmark_checked_weak_ptr.out) – using `checked_weak_ptr::get_shared` (modifies reference count on each access), access to `shared_ptr` in `master_ptr` synchronized by `atomic_{load,store}_explicit`
* [benchmark_shared_mutex_ptr.out](benchmarks/benchmark_shared_mutex_ptr.out) – sharing a `shared_ptr` among threads (modifies reference count on each access), synchronized by a `mutex`
* [benchmark_shared_ptr.out](benchmarks/benchmark_shared_ptr.out) – sharing a `shared_ptr` among threads (modifies reference count on each access), synchronized by `atomic_{load,store}_explicit`
* [benchmark_shared_rwlock_ptr.out](benchmarks/benchmark_shared_rwlock_ptr.out) – sharing a `shared_ptr` among threads (modifies reference count on each access), synchronized by a `shared_mutex`

**Results in [GNU Octave](https://www.gnu.org/software/octave/) format**, which can be loaded into Octave variables by the `load benchmark.octave` command: [benchmark.octave](benchmarks/benchmark.octave), containing two matrices for each `*.out` file. The matrix with the `benchmark_` prefix has the same content as the respective `*.out` file. The matrix without the prefix has all 5 runs for each tuple of parameters (in the first 3 columns) contained in a single row as 5 time values.

**Graphs.**
For each result matrix, two 3D graphs are shown, displaying the execution time per a single operation dependent on the number of threads and the ratio of write and read operations. Each time value is computed as the mean of 5 measurements. Each graph image file with suffix `_threadops` shows the total execution time divided by the number of iterations per thread. Each graph image file wit suffix `_allops` shows the total execution divided by the number of all operations, that is, by the product of the number of iterations per thread multiplied by the number of threads.

Graphs were created by a [GNU Octave function](benchmarks/create_graph.m).

Using `checked_shared_ptr::get_raw` with a mutex in `master_ptr`:
![checked_raw_ptr_mutex_threadops](benchmarks/checked_raw_ptr_mutex_threadops.png)
![checked_raw_ptr_mutex_allops](benchmarks/checked_raw_ptr_mutex_allops.png)

Using `checked_shared_ptr::get_raw` with atomic operations in `master_ptr`:
![checked_raw_ptr_threadops](benchmarks/checked_raw_ptr_threadops.png)
![checked_raw_ptr_allops](benchmarks/checked_raw_ptr_allops.png)

Using `checked_shared_ptr::get_shared` with a mutex in `master_ptr`:
![checked_shared_ptr_mutex_threadops](benchmarks/checked_shared_ptr_mutex_threadops.png)
![checked_shared_ptr_mutex_allops](benchmarks/checked_shared_ptr_mutex_allops.png)

Using `checked_shared_ptr::get_shared` with atomic operations in `master_ptr`:
![checked_shared_ptr_threadops](benchmarks/checked_shared_ptr_threadops.png)
![checked_shared_ptr_allops](benchmarks/checked_shared_ptr_allops.png)

Using `checked_weak_ptr::get_shared` with a mutex in `master_ptr`:
![checked_weak_ptr_mutex_threadops](benchmarks/checked_weak_ptr_mutex_threadops.png)
![checked_weak_ptr_mutex_allops](benchmarks/checked_weak_ptr_mutex_allops.png)

Using `checked_weak_ptr::get_shared` with atomic operations in `master_ptr`:
![checked_weak_ptr_threadops](benchmarks/checked_weak_ptr_threadops.png)
![checked_weak_ptr_allops](benchmarks/checked_weak_ptr_allops.png)

Using `shared_ptr` synchronized by a mutex:
![shared_mutex_ptr_threadops](benchmarks/shared_mutex_ptr_threadops.png)
![shared_mutex_ptr_allops](benchmarks/shared_mutex_ptr_allops.png)

Using `shared_ptr` synchronized by atomic operations:
![shared_ptr_threadops](benchmarks/shared_ptr_threadops.png)
![shared_ptr_allops](benchmarks/shared_ptr_allops.png)

Using `shared_ptr` synchronized by a read-write lock (implemented by a `shared_mutex`):
![shared_rwlock_ptr_threadops](benchmarks/shared_rwlock_ptr_threadops.png)
![shared_rwlock_ptr_allops](benchmarks/shared_rwlock_ptr_allops.png)

## Conclusion