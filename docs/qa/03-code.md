# Code

```rust
fn main() {
    let x: Vec<u32> = (0..10).map(|i| i * 2).collect();
	println!("tabbed {}", x.len()); // a deliberately long comment that runs far beyond the right edge of the code box and must stay reachable

    // blank line above
}
```

~~~python
def f():
    return "tilde fence"
~~~

    indented code
      keeps spaces

````md
```js
nested fence
```
````

```mermaid
graph TD
  A --> B
```

```
```

After the code.
