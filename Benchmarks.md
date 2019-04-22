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

The ratio of execution time for `checked_shared_ptr::get_shared` (shown in graph [checked_shared_ptr_threadops](benchmarks/checked_shared_ptr_threadops.png)) and `checked_shared_ptr::get_raw` (shown in graph [checked_raw_ptr_threadops](benchmarks/checked_raw_ptr_threadops.png).
![ratio_shared_raw](benchmarks/ratio_shared_raw.png)

The ratio of execution time for `std::shared_ptr` (shown in graph [shared_ptr_threadops](benchmarks/shared_ptr_threadops.png)) and `checked_shared_ptr::get_shared` (shown in graph [checked_shared_ptr_threadops](benchmarks/checked_shared_ptr_threadops.png)).
![ratio_std_checked](benchmarks/ratio_std_checked.png)

## Conclusion

* The benchmarks were run on a machine with 12 CPUs (6 cores, 2 threads on each core). Therefore the available computing power grows up to 12 threads. Without any overhead, `threadops` (time divided by operations per thread) should be constant up to 12 threads and then grow linearly due to multiple threads scheduled on a single CPU. Similarly, `allops` (time divided by the product of threads and operations per thread) should decrease in the inverse proportion of the number of threads up to 12 threads due to increasing available computing power. Then it should be constant, as the total number of operations increases by the same factor as the amount of work allocated to each CPU. 
* Increasing execution time with increasing number of threads up to the number of CPUs is caused by increasing communication and synchronization overhead.
* Increasing execution time with number of threads greater than the number of CPUs is caused both by increasing overhead and increasing work scheduled to each CPU.
* There is not a great difference between using an explicit mutex and standard library specializations of atomic operations for synchronizing access to `std::shared_ptr` in `master_ptr`.
* When sharing `std::shared_ptr`, using mutex is about twice as fast as atomic operations. Using read-write lock (`std::shared_mutex`) is a bit slower than a normal (exclusive) mutex. There is an unexplained execution time peak for 2 threads.
* _Except a single thread performing as many writes as reads, the `checked_ptr` library is faster than using `std::shared_ptr`._ For a single thread, the speedup is probably caused by the overhead of explicit atomic operations on `std::shared_ptr`.
* _For all cases where the number of reads is significantly bigger (10 times or more) than the number of writes and there is any parallelism (more than one thread), the `checked_shared_ptr::get_raw` is the fastest method, by at least an order of magnitude, because it needs just one test of an atomic Boolean flag and no modification of reference counters per read operation._
* Operations implemented by `checked_shared_ptr::get_shared` and `checked_weak_ptr::get_shared` are dominated by the cost of modifying reference counters. Hence the time depends on the overhead caused by an increasing number of threads. The time is almost independent on the ration of read/write operations, because reference counters are modified even for reads.
* The cost of `checked_weak_ptr::get_shared` is significantly greater thant `checked_shared_ptr::get_shared` for some unexplained reason.

The final conclusion is that for RCU (read-copy-update) workloads with data structures read frequently but seldom updated, `checked_ptr` library is much faster than using `std::shared_ptr`. There are some unexplained observations in benchmarks, which could be investigated by further research.